####################################################
################## IAM (Identities) ################
####################################################
# This file groups every IAM identity the EKS stack
# relies on. They are declared in the order in which
# they are consumed during cluster bring-up:
#   1. Cluster role      -> (created) needed by the control plane
#   2. Admin user        -> (pre-existing) programmatic access to EKS cluser
#   3. Node group role   -> (created) needed by the worker nodes
####################################################

####################################################
# 1. EKS Cluster Role (managed by this stack)
####################################################
# Service role assumed by the EKS control plane. The
# control plane needs AmazonEKSClusterPolicy to manage
# AWS resources on the cluster's behalf.

# Trust policy: allow the EKS service to assume the role.
data "aws_iam_policy_document" "eks_cluster_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_cluster_role" {
  name               = "eks-cluster-access-role"
  assume_role_policy = data.aws_iam_policy_document.eks_cluster_assume_role.json
  tags               = local.tags
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

####################################################
# 2. EKS Cluster Admin User (pre-existing prerequisite)
####################################################
# IAM user that receives cluster-admin access through the
# EKS access entry / policy association in eks.tf.
#
# This user is NOT created here: it must already exist in
# AWS with programmatic access enabled, and is used to run
# this Terraform stack. See README.md for the policies it
# needs. We only look it up so the access-entry resources
# can reference its ARN.
data "aws_iam_user" "eks_admin_user" {
  user_name = var.eks_cluster_admin_user
}

####################################################
# 3. EKS Node Group Role (managed by this stack)
####################################################
# Role assumed by the EC2 worker nodes joining the cluster.
# Unlike the two identities above, this one is created and
# owned here. The worker nodes need the three AWS-managed
# policies below to register with the cluster, pull images
# and run the VPC CNI.

# Trust policy: allow EC2 instances to assume the role.
data "aws_iam_policy_document" "eks_node_group_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_node_group_role" {
  name               = "eks-nodegroup-role"
  assume_role_policy = data.aws_iam_policy_document.eks_node_group_assume_role.json
  tags               = local.tags
}

# AWS-managed policies required by every EKS worker node.
resource "aws_iam_role_policy_attachment" "eks_node_group_policies" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
  ])

  role       = aws_iam_role.eks_node_group_role.name
  policy_arn = each.value
}
