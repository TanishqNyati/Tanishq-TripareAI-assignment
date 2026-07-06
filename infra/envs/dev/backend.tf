terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Each environment keeps fully separate state via a different key, in
  # the bucket/table created by infra/bootstrap. Replace bucket and
  # dynamodb_table below with the outputs from `terraform apply` in
  # infra/bootstrap (see infra/bootstrap/README or the root README).
  #
  # Backend blocks can't use variables, so these values are literal -
  # update them once after running bootstrap, and again only if you ever
  # recreate the bootstrap bucket/table.
  backend "s3" {
    bucket         = "demo-app-tfstate-REPLACE_WITH_ACCOUNT_ID"
    key            = "demo-app/dev/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "demo-app-terraform-locks"
    encrypt        = true
  }
}
