output "bucket_name" {
  description = "Copy this into the bucket = \"...\" line of envs/dev/backend.tf and envs/prod/backend.tf"
  value       = aws_s3_bucket.terraform_state.id
}

output "dynamodb_table_name" {
  description = "Copy this into the dynamodb_table = \"...\" line of envs/dev/backend.tf and envs/prod/backend.tf"
  value       = aws_dynamodb_table.terraform_locks.name
}

output "aws_region" {
  value = var.aws_region
}
