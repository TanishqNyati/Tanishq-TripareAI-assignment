module "network" {
  source = "../../modules/network"

  project_name = var.project_name
  environment  = "prod"

  vpc_cidr                 = var.vpc_cidr
  azs                      = var.azs
  public_subnet_cidrs      = var.public_subnet_cidrs
  private_app_subnet_cidrs = var.private_app_subnet_cidrs
  private_db_subnet_cidrs  = var.private_db_subnet_cidrs

  # Prod gets a NAT gateway per AZ for full resilience (no shared single
  # point of failure across AZs)
  single_nat_gateway = false

  container_port = var.container_port
  db_port        = var.db_engine == "postgres" ? 5432 : 3306
}

module "rds" {
  source = "../../modules/rds"

  project_name          = var.project_name
  environment           = "prod"
  vpc_security_group_id = module.network.rds_security_group_id
  subnet_ids            = module.network.private_db_subnet_ids

  engine         = var.db_engine
  engine_version = var.db_engine_version
  db_name        = var.db_name
  db_username    = var.db_username
  db_password    = var.db_password

  # --- Prod sizing: larger, resilient, protected ---
  instance_class          = "db.r6g.large"
  allocated_storage       = 100
  max_allocated_storage   = 500
  multi_az                = true
  backup_retention_period = 30   # a full month of automated backups
  deletion_protection     = true # blocks accidental terraform destroy / console delete
  skip_final_snapshot     = false
}

module "ecs" {
  source = "../../modules/ecs"

  project_name = var.project_name
  environment  = "prod"
  aws_region   = var.aws_region

  vpc_id                 = module.network.vpc_id
  public_subnet_ids      = module.network.public_subnet_ids
  private_app_subnet_ids = module.network.private_app_subnet_ids
  alb_security_group_id  = module.network.alb_security_group_id
  ecs_security_group_id  = module.network.ecs_security_group_id

  container_image = var.container_image
  container_port  = var.container_port

  # --- Prod sizing: more CPU/memory, more tasks, ALB protected, longer logs ---
  task_cpu                    = "1024"
  task_memory                 = "2048"
  desired_count               = 3
  enable_deletion_protection  = true
  log_retention_days          = 90

  db_address  = module.rds.address
  db_port     = module.rds.port
  db_name     = module.rds.db_name
  db_username = var.db_username
}
