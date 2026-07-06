# infra/envs/dev/dev.tfvars
# Apply with: terraform apply -var-file=dev.tfvars
# db_password should come from TF_VAR_db_password or a secrets manager,
# never committed to version control.

aws_region   = "ap-south-1"
project_name = "demo-app"

db_engine   = "postgres"
db_username = "appadmin"
# db_password intentionally not set here - pass via TF_VAR_db_password

container_image = "nginx:latest"
