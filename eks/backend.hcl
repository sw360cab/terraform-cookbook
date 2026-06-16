# Backend configuration for remote state on S3.
# Used with: terraform init -backend-config=backend.hcl
#
# The bucket is created by the bootstrap stack in ./remote_state
# (run it once before the first remote init).
bucket = "gno-terraform-provision-state"
key    = "eks/terraform.tfstate"
region = "eu-west-1"
