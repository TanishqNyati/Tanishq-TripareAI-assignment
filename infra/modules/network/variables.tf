variable "project_name" {
  description = "Name prefix used for tagging and resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod, etc.)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "azs" {
  description = "Availability zones to use"
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (one per AZ)"
  type        = list(string)
}

variable "private_app_subnet_cidrs" {
  description = "CIDR blocks for private ECS subnets (one per AZ)"
  type        = list(string)
}

variable "private_db_subnet_cidrs" {
  description = "CIDR blocks for private RDS subnets (one per AZ)"
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "If true, create only one NAT gateway (cheaper, less resilient) instead of one per AZ. Recommended false for prod."
  type        = bool
  default     = false
}

variable "container_port" {
  description = "Port the ECS container listens on (used for the ECS security group rule)"
  type        = number
  default     = 80
}

variable "db_port" {
  description = "Port the database listens on (used for the RDS security group rule)"
  type        = number
  default     = 5432
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
