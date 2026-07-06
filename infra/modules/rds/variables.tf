variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_security_group_id" {
  description = "Security group id that is allowed to reach this database (the ECS SG)"
  type        = string
}

variable "subnet_ids" {
  description = "Private DB subnet ids for the DB subnet group"
  type        = list(string)
}

variable "engine" {
  description = "postgres or mysql"
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["postgres", "mysql"], var.engine)
    error_message = "engine must be either 'postgres' or 'mysql'."
  }
}

variable "engine_version" {
  type    = string
  default = "16.3"
}

variable "instance_class" {
  description = "RDS instance size - smaller for dev, larger for prod"
  type        = string
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "max_allocated_storage" {
  description = "Upper bound for storage autoscaling"
  type        = number
  default     = 100
}

variable "multi_az" {
  description = "Whether to run a Multi-AZ standby - typically false for dev, true for prod"
  type        = bool
}

variable "backup_retention_period" {
  description = "Days to retain automated backups - short for dev, long for prod"
  type        = number
}

variable "deletion_protection" {
  description = "Prevents accidental deletion - false for dev, true for prod"
  type        = bool
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot on destroy - true for dev convenience, false for prod safety"
  type        = bool
  default     = true
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_username" {
  type      = string
  sensitive = true
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "tags" {
  type    = map(string)
  default = {}
}

locals {
  name       = "${var.project_name}-${var.environment}"
  rds_engine = var.engine == "postgres" ? "postgres" : "mysql"
  db_port    = var.engine == "postgres" ? 5432 : 3306
}
