# ── Restore ──────────────────────────────────────────────────────────────────

variable "recovery_point" {
  description = "ARN of the AWS Backup recovery point to restore (must be in the same region)."
  type        = string
}

variable "backup_vault_name" {
  description = "AWS Backup vault holding the recovery point. Override with your custom vault; defaults to the account's Default vault."
  type        = string
  default     = "Default"
}

variable "region" {
  description = "AWS region to operate in. The recovery point and the restored volume must live here."
  type        = string
  default     = "eu-west-1"
}

variable "availability_zone" {
  description = "AZ to restore the EBS volume into. Defaults to the first AZ of the region when left empty."
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type for the restore worker."
  type        = string
  default     = "t3.micro"
}
