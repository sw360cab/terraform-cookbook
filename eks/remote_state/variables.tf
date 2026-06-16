variable "bucket" {
  type        = string
  description = "Bucket name where Terraform will remotely push and pull State"
  default     = "terraform-provision-state"
}

variable "region" {
  type        = string
  description = "AWS region where resources should be provisioned"
}
