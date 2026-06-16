# IAM identities (cluster role, admin user, node group role) live in iam.tf
resource "aws_eks_cluster" "eks_tf" {
  name     = local.cluster_name
  version  = local.kube_version
  role_arn = aws_iam_role.eks_cluster_role.arn

  access_config {
    authentication_mode = "API"
    ## Currently already provisioning with `eks_admin_role` credentials
    # adds the current caller identity as an administrator 
    # bootstrap_cluster_creator_admin_permissions = true
  }

  enabled_cluster_log_types = ["scheduler", "controllerManager"]
  upgrade_policy {
    support_type = "STANDARD"
  }

  vpc_config {
    subnet_ids              = toset(concat(module.vpc_for_eks.public_subnets, module.vpc_for_eks.private_subnets))
    security_group_ids      = [aws_security_group.eks_sg.id]
    endpoint_public_access  = true
    endpoint_private_access = true
  }

  # # Enable encryption for Kubernetes Secrets
  # encryption_config {
  #   provider {
  #     key_arn = var.eks_kms_key_id
  #   }
  #   resources = ["secrets"]
  # }

  depends_on = [
    module.vpc_for_eks,
    # Control plane must not be created before its policy is attached.
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]
}

resource "aws_eks_access_entry" "access_entry" {
  cluster_name  = aws_eks_cluster.eks_tf.name
  principal_arn = data.aws_iam_user.eks_admin_user.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "access_policy" {
  cluster_name  = aws_eks_cluster.eks_tf.name
  principal_arn = data.aws_iam_user.eks_admin_user.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

####################################################
#################### Add-ons #######################
####################################################

data "aws_eks_addon_version" "latest" {
  for_each           = local.eks_addons
  addon_name         = each.key
  kubernetes_version = local.kube_version
  most_recent        = true
}

resource "aws_eks_addon" "addons" {
  for_each = local.eks_addons

  cluster_name                = aws_eks_cluster.eks_tf.name
  addon_name                  = each.key
  addon_version               = data.aws_eks_addon_version.latest[each.key].version
  resolve_conflicts_on_update = "PRESERVE"

  # Note: this is needed especially for CoreDNS add-on
  depends_on = [aws_eks_node_group.eks_nodes]
}


####################################################
########### EKS Assume Role Iam Policy #############
####################################################

data "aws_iam_policy_document" "eks_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    actions = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]
  }
}
