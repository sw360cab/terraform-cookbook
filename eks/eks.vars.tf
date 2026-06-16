variable "eks_node_group_ami" {
  description = "ami for node group"
  default     = "BOTTLEROCKET_x86_64"
}

# variable "eks_kms_key_id" {
#   type        = string
#   description = "KMS key to use for envelope encryption at EKS cluster level."
# }

variable "node_groups" {
  description = "node groups configs"
  type = map(object({
    description     = string
    instance_type   = string
    single_az       = optional(bool, false)
    scaling_min     = number
    scaling_max     = number
    scaling_desired = number
    max_unavailable = number
    user_data       = optional(string)
    labels          = optional(map(string))
    taints = optional(list(object({
      key    = string
      value  = string
      effect = string
      }))
    )
  }))
  default = {
    "generic" : {
      description     = "generic nodes"
      instance_type   = "c6i.large"
      scaling_desired = 1
      scaling_min     = 1
      scaling_max     = 3
      max_unavailable = 10
    },

    "validator" : {
      description     = "validator nodes"
      instance_type   = "c6in.xlarge"
      scaling_desired = 1
      scaling_min     = 1
      scaling_max     = 6
      max_unavailable = 20
      labels = {
        "reserved" : "validator-node"
        # FIXME: this prevents node group to join kubelet
        # "node-role.kubernetes.io/validator" : "validator"
      }
      taints = [{
        key    = "type"
        value  = "validator"
        effect = "NO_SCHEDULE"
        }
      ]
    },
  }
}
