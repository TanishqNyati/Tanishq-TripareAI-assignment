terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Separate state key (and ideally a separate AWS account) from dev, in
  # the SAME bucket/table created by infra/bootstrap unless you've chosen
  # to bootstrap a second, prod-only account. Replace the placeholders
  # below with the outputs from `terraform apply` in infra/bootstrap.
  backend "s3" {
    bucket         = "demo-app-tfstate-REPLACE_WITH_ACCOUNT_ID"
    key            = "demo-app/prod/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "demo-app-terraform-locks"
    encrypt        = true
  }
}
