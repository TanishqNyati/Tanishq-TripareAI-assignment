# Demo Application Infrastructure Assignment

This repository contains the infrastructure and database setup required for the assignment.

---

# Project Structure

```
.
├── infra/
│   ├── bootstrap/
│   ├── envs/
│   └── modules/
│
├── db/
│   ├── docker-compose.yml
│   ├── init-scripts/
│   │     ├── 01_create_tables.sql
│   │     └── 02_seed_data.sql
│   ├── scripts/
│   │     ├── backup.sh
│   │     ├── restore.sh
│   │     ├── backup.ps1
│   │     └── restore.ps1
│   └── backups/
│
└── README.md
```

---

# Objective

This project demonstrates:

- AWS Infrastructure provisioning using Terraform
- Local PostgreSQL setup using Docker Compose
- Database schema creation
- Seed data initialization
- Database backup
- Database restore

---

# Prerequisites

Install the following:

- Terraform >= 1.5
- Docker Desktop
- Docker Compose
- Git

---

# Part 1 - Infrastructure Deployment

Navigate to the Terraform environment.

```bash
cd infra/envs/dev
```

Initialize Terraform.

```bash
terraform init
```

Review execution plan.

```bash
terraform plan -var-file=dev.tfvars
```

Deploy infrastructure.

```bash
terraform apply -var-file=dev.tfvars
```

Destroy infrastructure when finished.

```bash
terraform destroy -var-file=dev.tfvars
```

---

# Part 2 - Start Local Database

Navigate to the database folder.

```bash
cd db
```

Start PostgreSQL.

```bash
docker compose up -d
```

Verify container.

```bash
docker ps
```

---

# Part 3 - Verify Database

Connect to PostgreSQL.

```bash
docker exec -it postgres psql -U postgres hotel_db
```

List tables.

```sql
\dt
```

Expected tables

- hotel_bookings
- booking_events

Verify data.

```sql
SELECT * FROM hotel_bookings;
```

```sql
SELECT * FROM booking_events;
```

---

# Part 4 - Seed Data

The seed data is automatically loaded during container initialization from:

```
init-scripts/02_seed_data.sql
```

Verify records.

```sql
SELECT COUNT(*) FROM hotel_bookings;
```

```sql
SELECT COUNT(*) FROM booking_events;
```

---

# Part 5 - Backup Database

Linux/macOS

```bash
./scripts/backup.sh
```

Windows

```powershell
.\scripts\backup.ps1
```

Backup files are stored in:

```
db/backups/
```

---

# Part 6 - Restore Database

Linux/macOS

```bash
./scripts/restore.sh backups/<backup-file>.sql
```

Windows

```powershell
.\scripts\restore.ps1 .\backups\<backup-file>.sql
```

---

# Verification

Delete a sample record.

```sql
DELETE FROM hotel_bookings;
```

Restore the backup.

```bash
./scripts/restore.sh backups/<backup-file>.sql
```

Verify that the deleted record has been restored.

```sql
SELECT * FROM hotel_bookings;
```

---

# Cleanup

Stop the database.

```bash
docker compose down
```

Remove infrastructure.

```bash
cd infra/envs/dev

terraform destroy -var-file=dev.tfvars
```

---

# Deliverables

✔ Terraform infrastructure

✔ Docker Compose database

✔ Database schema migration

✔ Seed data

✔ Backup scripts

✔ Restore scripts

✔ Complete setup documentation
