variable "ec2_name" {
  type        = string
  description = "Name of the ec2 instance."
}

variable "region" {
  type        = string
  description = "AWS region where resources should be provisioned."
  default     = "eu-west-1"
}

variable "ami" {
  type        = string
  description = "Instance AMI."
  default     = "ami-06468be052a4195a6" # Ubuntu 26.04 (eu-west-1)
}

variable "instance_type" {
  type        = string
  description = "Instance type of EC2 instance."
  default     = "t3.small"
}

variable "key_pair" {
  type        = string
  description = "Key Pair name to be used (without .pem extensions)."
}

variable "vpc_id" {
  type        = string
  # public subnets are discovered automatically (route tables with a 0.0.0.0/0 route to an internet gateway)"
  description = "VPC where the instance is launched."
}

variable "vpc_sg_ids" {
  type        = list(string)
  description = "Security Groups to attach to the instance. Defaults to the VPC's default security group when left empty."
  default     = []
}
