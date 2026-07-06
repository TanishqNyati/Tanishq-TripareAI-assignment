# infra/envs/prod/prod.tfvars
# Apply with: terraform apply -var-file=prod.tfvars
# db_password must come from a secrets manager or TF_VAR_db_password
# injected by the CI/CD pipeline - never committed to version control.

aws_region   = "ap-south-1"
project_name = "demo-app"

db_engine   = "postgres"
db_username = "appadmin"
# db_password intentionally not set here - pass via TF_VAR_db_password
# or, better, wire in aws_secretsmanager_secret_version in a real pipeline

container_image = "nginx:latest" # replace with your production ECR image + tag
