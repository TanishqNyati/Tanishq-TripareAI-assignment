# demo-app infrastructure

## First-time setup (run once, in this order)

There's a chicken-and-egg problem with Terraform remote state: the S3
bucket and DynamoDB table that `dev`/`prod` use as their backend don't
exist yet, and you can't store *their own* creation in a backend that
doesn't exist. `infra/bootstrap` solves this by using local state just
for itself.

### 1. Create the state backend (S3 bucket + DynamoDB lock table)

Recommended: run this locally, once, from your own machine with valid
AWS credentials (it's infrequent and touching real account-level
resources, so a human running it directly is simpler and safer than
wiring up CI for it):

```bash
cd infra/bootstrap
terraform init
terraform plan
terraform apply
```

Take note of the two outputs:

```
bucket_name         = "demo-app-tfstate-123456789012"
dynamodb_table_name = "demo-app-terraform-locks"
```

**Keep `infra/bootstrap/terraform.tfstate` safe** (e.g. commit it to a
private repo, or copy it somewhere durable) — it's the only record of
these two resources' state until you migrate it elsewhere.

Alternatively, trigger `.github/workflows/terraform-bootstrap.yml`
manually via the Actions tab (`workflow_dispatch`, choose `plan` first,
then `apply`). It persists bootstrap state as a workflow artifact between
runs — fine to start, but for real long-term use consider moving that
state file somewhere more durable than artifacts (they expire).

### 2. Point dev/prod at the real bucket/table

Edit `infra/envs/dev/backend.tf` and `infra/envs/prod/backend.tf`,
replacing the placeholders:

```hcl
backend "s3" {
  bucket         = "demo-app-tfstate-123456789012"  # <- from bootstrap output
  key            = "demo-app/dev/terraform.tfstate"  # already correct, no change needed
  region         = "ap-south-1"
  dynamodb_table = "demo-app-terraform-locks"        # <- from bootstrap output
  encrypt        = true
}
```

### 3. Initialize and deploy an environment

```bash
cd infra/envs/dev
terraform init
terraform plan  -var-file=dev.tfvars -var="db_password=$TF_VAR_db_password"
terraform apply -var-file=dev.tfvars -var="db_password=$TF_VAR_db_password"
```

Repeat under `infra/envs/prod` with `prod.tfvars` when you're ready for
production. Never run `apply` against prod without a plan review — the
PR-triggered `terraform-plan.yml` workflow covers that automatically for
any PR touching `infra/**`.

## Repo layout

```
.github/workflows/
  terraform-plan.yml       # runs fmt/init/validate/plan on every PR, posts result as a comment
  terraform-bootstrap.yml  # manual-only, creates the S3 bucket + DynamoDB table
infra/
  bootstrap/               # one-time state backend setup (local state)
  modules/
    network/                # VPC, subnets, NAT, ALB/ECS/RDS security groups
    ecs/                     # ALB, ECS cluster, task definition, service
    rds/                     # DB subnet group, RDS instance
  envs/
    dev/                     # small/cheap sizing, deletion_protection=false
    prod/                    # HA sizing, deletion_protection=true
```

## Required GitHub secrets

| Secret | Used by | Purpose |
|---|---|---|
| `AWS_TERRAFORM_ROLE_ARN` | both workflows | IAM role assumed via OIDC — no long-lived AWS keys stored in GitHub |
| `TF_VAR_DB_PASSWORD` | terraform-plan.yml | RDS master password, injected only at plan time |

Set up the OIDC trust relationship between GitHub Actions and this IAM
role following AWS's [GitHub OIDC guide](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services)
before either workflow will authenticate successfully.
