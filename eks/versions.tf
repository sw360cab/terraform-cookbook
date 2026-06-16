terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # By default state is stored locally (a terraform.tfstate file on disk).
  #
  # OPTIONAL — remote state on S3: uncomment the block below, then run
  #   terraform init -backend-config=backend.hcl
  # bucket/key/region come from backend.hcl. Native S3 locking (use_lockfile)
  # means no DynamoDB table is required. See README.md.
  #
  # backend "s3" {
  #   encrypt      = true
  #   use_lockfile = true
  # }
}
