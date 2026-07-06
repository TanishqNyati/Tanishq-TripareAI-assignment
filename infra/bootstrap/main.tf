# ---------------------------------------------------------------------------
# This config bootstraps the Terraform remote state backend itself:
#   - one S3 bucket to hold state files for every environment
#   - one DynamoDB table for state locking
#
# It deliberately uses LOCAL state (no "backend" block below). You can't
# point this config at the S3 backend it's creating - that's a chicken-
# and-egg problem. Run this once, by hand, then never touch it again
# unless you need to change the bucket/table itself.
#
# After applying, copy the bucket_name output into:
#   infra/envs/dev/backend.tf
#   infra/envs/prod/backend.tf
# ---------------------------------------------------------------------------

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # No backend block on purpose - state for this config stays local.
  # Treat the resulting terraform.tfstate file as precious: back it up
  # somewhere (it's the only record of your state bucket/lock table).
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

locals {
  # Account id suffix keeps the bucket name globally unique without
  # requiring you to invent one by hand.
  bucket_name = "${var.project_name}-tfstate-${data.aws_caller_identity.current.account_id}"
}

# ---------------------------------------------------------------------------
# S3 bucket for Terraform state
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "terraform_state" {
  bucket = local.bucket_name

  # Guard rail: `terraform destroy` on this config won't silently delete
  # a bucket that might hold every environment's state.
  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name      = local.bucket_name
    Project   = var.project_name
    ManagedBy = "terraform-bootstrap"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled" # lets you recover a previous state file if one gets corrupted
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ---------------------------------------------------------------------------
# DynamoDB table for state locking (prevents two people/CI runs from
# applying at the same time and corrupting state)
# ---------------------------------------------------------------------------
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "${var.project_name}-terraform-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name      = "${var.project_name}-terraform-locks"
    Project   = var.project_name
    ManagedBy = "terraform-bootstrap"
  }
}
