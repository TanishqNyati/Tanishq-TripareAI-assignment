variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_app_subnet_ids" {
  type = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "ecs_security_group_id" {
  type = string
}

variable "container_image" {
  type    = string
  default = "nginx:latest"
}

variable "container_port" {
  type    = number
  default = 80
}

variable "task_cpu" {
  description = "Fargate task CPU units - smaller for dev, larger for prod"
  type        = string
}

variable "task_memory" {
  description = "Fargate task memory (MB) - smaller for dev, larger for prod"
  type        = string
}

variable "desired_count" {
  description = "Number of ECS tasks to run - typically 1-2 for dev, 3+ for prod"
  type        = number
}

variable "enable_deletion_protection" {
  description = "ALB deletion protection - false for dev, true for prod"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "CloudWatch log retention - short for dev, longer for prod"
  type        = number
  default     = 14
}

# Passed in from the rds module's outputs so the container knows how to
# reach the database (password is handled separately, see main.tf note).
variable "db_address" {
  type    = string
  default = ""
}

variable "db_port" {
  type    = number
  default = 5432
}

variable "db_name" {
  type    = string
  default = ""
}

variable "db_username" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}

locals {
  name = "${var.project_name}-${var.environment}"
}
