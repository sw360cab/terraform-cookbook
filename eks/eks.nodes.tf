####################################################
################## Launch Template #################
####################################################

resource "aws_launch_template" "eks_ng_launch_template" {
  for_each = var.node_groups
  name     = "${var.eks0_project}-launch-template-${each.key}"

  block_device_mappings {
    device_name = "/dev/xvdb"
    ebs {
      volume_size           = 40
      volume_type           = "gp3"
      delete_on_termination = true
    }
  }

  capacity_reservation_specification {
    capacity_reservation_preference = "open"
  }
  disable_api_stop        = true
  disable_api_termination = true
  ebs_optimized           = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
    instance_metadata_tags      = "enabled"
  }

  user_data = (
    each.value.user_data != null ?
    base64encode(each.value.user_data) :
    null
  )

  monitoring {
    enabled = true
  }

  network_interfaces { # Nodes will resides into VPC's private subnets
    associate_public_ip_address = false
  }

  tag_specifications {
    resource_type = "instance"
    tags = merge(local.tags,
      {
        Name = title(each.key)
      }
    )
  }

  tag_specifications {
    resource_type = "volume"
    tags = merge(local.tags,
      {
        Name = title(each.key)
      }
    )
  }
}

####################################################
################### Node Groups ####################
####################################################

# IAM node group role is defined in iam.tf
resource "aws_eks_node_group" "eks_nodes" {
  for_each        = var.node_groups
  cluster_name    = aws_eks_cluster.eks_tf.name
  node_group_name = "${var.eks0_project}-ng-${each.key}"
  node_role_arn   = aws_iam_role.eks_node_group_role.arn
  # Possibility to limit available subnets as well as falling back to VPC's private subnets
  subnet_ids = each.value.single_az ? [module.vpc_for_eks.private_subnets[0]] : module.vpc_for_eks.private_subnets
  scaling_config {
    desired_size = each.value.scaling_desired
    min_size     = each.value.scaling_min
    max_size     = each.value.scaling_max
  }

  update_config {
    max_unavailable_percentage = each.value.max_unavailable
  }
  ami_type       = var.eks_node_group_ami
  instance_types = [each.value.instance_type]
  capacity_type  = "ON_DEMAND"
  launch_template {
    id      = aws_launch_template.eks_ng_launch_template[each.key].id
    version = "$Latest"
  }

  labels = each.value.labels
  tags = {
    "Name" : title("EKS-${aws_eks_cluster.eks_tf.name}-ng-${each.key}")
  }

  # Dynamically add taints if they exist
  dynamic "taint" {
    for_each = each.value.taints != null ? each.value.taints : []

    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  # Allow external changes without Terraform plan difference
  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
  depends_on = [
    aws_eks_access_policy_association.access_policy,
    aws_launch_template.eks_ng_launch_template,
    # Node group must not be created before the role's managed
    # policies are attached, otherwise nodes fail to join.
    aws_iam_role_policy_attachment.eks_node_group_policies
  ]
}
