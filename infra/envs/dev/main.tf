module "network" {
  source = "../../modules/network"

  project_name = var.project_name
  environment  = "dev"

  vpc_cidr                  = var.vpc_cidr
  azs                       = var.azs
  public_subnet_cidrs       = var.public_subnet_cidrs
  private_app_subnet_cidrs  = var.private_app_subnet_cidrs
  private_db_subnet_cidrs   = var.private_db_subnet_cidrs

  # Cost-saving for dev: a single shared NAT gateway instead of one per AZ
  single_nat_gateway = true

  container_port = var.container_port
  db_port        = var.db_engine == "postgres" ? 5432 : 3306
}

module "rds" {
  source = "../../modules/rds"

  project_name           = var.project_name
  environment            = "dev"
  vpc_security_group_id  = module.network.rds_security_group_id
  subnet_ids             = module.network.private_db_subnet_ids

  engine         = var.db_engine
  engine_version = var.db_engine_version
  db_name        = var.db_name
  db_username    = var.db_username
  db_password    = var.db_password

  # --- Dev sizing: small, cheap, disposable ---
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  max_allocated_storage   = 50
  multi_az                = false
  backup_retention_period = 1     # minimal retention, dev data isn't precious
  deletion_protection     = false # allow easy teardown
  skip_final_snapshot     = true
}

module "ecs" {
  source = "../../modules/ecs"

  project_name = var.project_name
  environment  = "dev"
  aws_region   = var.aws_region

  vpc_id                  = module.network.vpc_id
  public_subnet_ids       = module.network.public_subnet_ids
  private_app_subnet_ids  = module.network.private_app_subnet_ids
  alb_security_group_id   = module.network.alb_security_group_id
  ecs_security_group_id   = module.network.ecs_security_group_id

  container_image = var.container_image
  container_port  = var.container_port

  # --- Dev sizing: small, single task, short log retention ---
  task_cpu                   = "256"
  task_memory                = "512"
  desired_count               = 1
  enable_deletion_protection = false
  log_retention_days         = 7

  db_address  = module.rds.address
  db_port     = module.rds.port
  db_name     = module.rds.db_name
  db_username = var.db_username
}
