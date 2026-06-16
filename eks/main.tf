provider "aws" {
  region = var.eks_region
}

locals {
  cluster_name    = "${var.eks0_project}-cluster"
  vpc_name        = "${var.eks0_project}-vpc"
  node_group_role = "eks-nodegrouprole"
  kube_version = var.kube_version

  tags = {
    Terraform   = "true"
    Environment = "Dev"
    Project     = var.eks0_project
    CreatedBy   = "terraform"
  }

  eks_addons = toset([
    "kube-proxy",
    "vpc-cni",
    "eks-pod-identity-agent",
    "coredns"
  ])
}

output "eks_cluster_id" {
  description = "Generated Cluster id"
  value       = aws_eks_cluster.eks_tf.id
}

output "kube-config" {
  description = "command to update kube context to newly created cluster"
  value       = <<EOT
Please switch Kube Context to the cluster just created
AWS_PROFILE=<optional_AWS_profile> aws eks update-kubeconfig --region ${var.eks_region} --name ${aws_eks_cluster.eks_tf.name}
  EOT
}
