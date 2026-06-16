variable "eks0_project" {
  description = "The project which the provisioning operation is referring to"
}

variable "eks_cluster_admin_user" {
  description = "reference to the username of the IAM user who will admin the cluster."
  validation {
    condition     = length(trimspace(var.eks_cluster_admin_user)) > 0
    error_message = "eks_cluster_admin_user cannot be empty."
  }
}

variable "eks_region" {
  type        = string
  description = "AWS region where resources should be provisioned"
  default     = "eu-west-1"
}

variable "kube_version" {
  type        = string
  description = "Kubernetes Version used in the current cluster"
  default     = "1.36"
}

variable "vpc_sg_inbound_ports" {
  description = "list of inbound ports"
  type = map(object({
    port        = number
    description = string
  }))
  default = {
    "http" : {
      port        = 80
      description = "HTTP"
    },
    "https" : {
      port        = 443
      description = "HTTPS"
    },
    "web3-p2p" : {
      port        = 26656
      description = "Blockchain P2P"
    },
  }
}
