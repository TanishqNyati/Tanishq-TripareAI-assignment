output "endpoint" {
  description = "Private RDS endpoint (host:port) - only reachable from within the VPC"
  value       = aws_db_instance.main.endpoint
}

output "address" {
  description = "Private RDS hostname without port"
  value       = aws_db_instance.main.address
}

output "port" {
  value = local.db_port
}

output "db_name" {
  value = aws_db_instance.main.db_name
}
