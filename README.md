# AWS Terraform DevOps Project

A production-style, 3-tier web application infrastructure on AWS, built entirely with Terraform and deployed through GitLab CI/CD.

- Tier 1: Application Load Balancer in public subnets
- Tier 2: Auto Scaling group of EC2 servers (NGINX) in private subnets
- Tier 3: RDS PostgreSQL in private database subnets

There are three environments (dev, staging, prod) that share the same reusable modules.

## Table of contents

1. [What this project builds](#what-this-project-builds)
2. [Architecture](#architecture)
3. [Project structure](#project-structure)
4. [AWS services used](#aws-services-used)
5. [How to run](#how-to-run)
6. [CI/CD](#cicd)
7. [Monitoring and alerts](#monitoring-and-alerts)
8. [Security](#security)
9. [Disaster recovery](#disaster-recovery)
10. [Cost](#cost)
11. [How the modules fit together](#how-the-modules-fit-together)
12. [Verify the project](#verify-the-project)
13. [Interview explanation](#interview-explanation)
14. [Troubleshooting](#troubleshooting)

## What this project builds

In simple words: one command creates a private network, a load balancer that faces the internet, web servers that only the load balancer can reach, and a database that only the web servers can reach. Alarms send an email when something goes wrong.

| Layer | What is created | Who can reach it |
|---|---|---|
| Public | Load balancer, NAT Gateway | The internet (ports 80 and 443) |
| Application | EC2 servers in an Auto Scaling group | Only the load balancer |
| Database | RDS PostgreSQL | Only the application servers (port 5432) |

## Architecture

```mermaid
flowchart TD
    U["Internet users"] -->|"HTTPS 443 or HTTP 80"| R53["Route 53 (optional domain)"]
    R53 --> ALB
    U --> ALB

    subgraph VPC["VPC"]
        subgraph PUB["Public subnets (2 AZs)"]
            ALB["Application Load Balancer"]
            NAT["NAT Gateway"]
        end
        subgraph APP["Private application subnets (2 AZs)"]
            EC2A["EC2 server (NGINX)"]
            EC2B["EC2 server (NGINX)"]
        end
        subgraph DB["Private database subnets (2 AZs)"]
            RDS[("RDS PostgreSQL")]
        end
    end

    ALB -->|"app port"| EC2A
    ALB -->|"app port"| EC2B
    EC2A -->|"5432"| RDS
    EC2B -->|"5432"| RDS
    EC2A -->|"updates"| NAT
    EC2B -->|"updates"| NAT
    NAT --> IGW["Internet Gateway"]

    ASG["Auto Scaling group"] -.->|"manages"| EC2A
    ASG -.->|"manages"| EC2B
    ACM["ACM certificate"] -.-> ALB
    SM["Secrets Manager (DB password)"] -.-> RDS
    EC2A -.->|"reads secret"| SM
    CW["CloudWatch metrics, logs, alarms"] -.-> EC2A
    CW -.-> ALB
    CW -.-> RDS
    CW --> SNS["SNS email alerts"]
```

How a request travels:

```mermaid
sequenceDiagram
    participant User
    participant ALB as Load Balancer
    participant App as EC2 (NGINX)
    participant DB as RDS PostgreSQL
    User->>ALB: Request
    ALB->>App: Forward to a healthy server
    App->>DB: Query on port 5432
    DB-->>App: Result
    App-->>ALB: Response
    ALB-->>User: Response
```

## Project structure

```
aws-terraform-devops-project/
├── bootstrap/                 One-time setup of the S3 state bucket and DynamoDB lock table
├── modules/
│   ├── vpc/                   VPC, subnets, gateways, route tables, flow logs
│   ├── security/              Security groups for ALB, app and database
│   ├── alb/                   Load balancer, target group, listeners
│   ├── acm/                   HTTPS certificate (optional)
│   ├── route53/               DNS record (optional)
│   ├── rds/                   PostgreSQL database
│   ├── iam/                   Role and instance profile for servers
│   ├── ec2/                   Launch template and Auto Scaling group
│   └── monitoring/            SNS topic and CloudWatch alarms
├── environments/
│   ├── dev/                   main.tf variables.tf outputs.tf terraform.tf terraform.tfvars tests/
│   ├── staging/
│   └── prod/
├── scripts/
│   └── verify_project.py      Checks the whole project
├── .gitlab-ci.yml             Pipeline
└── README.md
```

Each folder has its own README with a short explanation and a flowchart.

## AWS services used

| AWS service | Purpose |
|---|---|
| VPC, subnets, route tables, IGW, NAT | Isolated network with public and private tiers |
| EC2 and Auto Scaling | Application servers that scale on CPU |
| Application Load Balancer | Spreads traffic and checks server health |
| RDS PostgreSQL | Application database |
| IAM | Least-privilege role for the servers |
| S3 | Terraform remote state with versioning and encryption |
| DynamoDB | Terraform state locking |
| CloudWatch | Metrics, memory, logs, alarms |
| SNS | Email notifications |
| Secrets Manager | Database password, created and rotated by RDS |
| ACM | Free HTTPS certificate |
| Route 53 | Domain name pointing to the load balancer |
| Systems Manager | Shell access to private servers without SSH |

## How to run

### Prerequisites

- An AWS account and credentials configured locally (`aws configure`)
- Terraform 1.5 or newer (or OpenTofu)
- Git
- Optional for HTTPS: a Route 53 hosted zone

### Step 1: Create the remote state backend (one time)

```bash
cd bootstrap
terraform init
terraform apply
```

Copy the outputs `state_bucket_name` and `lock_table_name`. The bootstrap stack itself keeps a local state file, which is normal for this one-time step.

### Step 2: Initialise an environment

```bash
cd ../environments/dev

terraform init \
  -backend-config="bucket=<state_bucket_name>" \
  -backend-config="region=ap-south-1" \
  -backend-config="dynamodb_table=<lock_table_name>" \
  -backend-config="encrypt=true"
```

### Step 3: Set your values

Edit `terraform.tfvars`. At minimum change `alert_email` to your real address.

### Step 4: Format, validate, plan, apply

```bash
terraform fmt -recursive
terraform validate
terraform test
terraform plan -out=tfplan
terraform apply tfplan
```

### Step 5: Confirm the email subscription

AWS sends a confirmation email to `alert_email`. Click the link or alarms will not be delivered.

### Step 6: Test the application

```bash
terraform output app_url
curl -i "$(terraform output -raw app_url)/health"
```

Expected result: HTTP 200 and the body `ok`. Opening the `app_url` in a browser shows the server instance id. Refresh a few times in staging or prod and the instance id changes because the load balancer rotates between servers.

Wait about 5 minutes after apply, because the servers need time to install NGINX and pass health checks.

### Step 7: Enable HTTPS (optional)

Set these in `terraform.tfvars` and apply again:

```hcl
domain_name    = "app.example.com"
hosted_zone_id = "Z0123456789ABCDEFGHIJ"
```

The project then creates the certificate, validates it through DNS, adds the HTTPS listener, redirects HTTP to HTTPS and creates the DNS record.

### Step 8: Destroy when finished

```bash
terraform destroy
```

Always destroy test environments. Prod has deletion protection on, so set `db_deletion_protection = false` and `alb_deletion_protection = false`, apply, and then destroy.

### Run flow

```mermaid
flowchart LR
    A["bootstrap: terraform apply"] --> B["Copy bucket and table names"]
    B --> C["environment: terraform init with backend config"]
    C --> D["Edit terraform.tfvars"]
    D --> E["fmt, validate, test"]
    E --> F["terraform plan"]
    F --> G["terraform apply"]
    G --> H["Confirm SNS email"]
    H --> I["curl app_url/health"]
    I --> J["terraform destroy when done"]
```

## CI/CD

The pipeline is in `.gitlab-ci.yml`.

```mermaid
flowchart LR
    P["git push or merge request"] --> F["fmt: terraform fmt -check"]
    F --> V["validate: init, validate, test for dev, staging, prod"]
    V --> PC["project-checks: verify_project.py"]
    PC --> S["security-scan: Trivy"]
    S --> PL["plan: dev, staging, prod"]
    PL --> AD["apply:dev (manual)"]
    AD --> AS["apply:staging (manual)"]
    AS --> AP["apply:prod (manual)"]
```

| Stage | What it does |
|---|---|
| fmt | Fails if the code is not formatted |
| validate | Runs `init`, `validate` and `terraform test` for each environment |
| project-checks | Runs the Python verification script |
| security-scan | Trivy scans the Terraform for misconfigurations (does not block the pipeline) |
| plan | Creates a plan file for each environment and saves it as an artifact |
| apply | Manual button. Applies exactly the saved plan. Staging needs dev first, prod needs staging first |
| destroy | Manual button per environment |

Plans run on merge requests and on the default branch. Apply and destroy only appear on the default branch.

### GitLab setup

1. Create an empty GitLab project and push this repository to it.
2. Go to Settings, CI/CD, Variables and add:

| Variable | Value | Options |
|---|---|---|
| `AWS_ACCESS_KEY_ID` | Key of a deploy user | Masked, protected |
| `AWS_SECRET_ACCESS_KEY` | Secret of a deploy user | Masked, protected |
| `TF_STATE_BUCKET` | Output `state_bucket_name` from bootstrap | |
| `TF_LOCK_TABLE` | Output `lock_table_name` from bootstrap | |
| `TF_VAR_alert_email` | Your alert email address | |

3. Optionally set `AWS_DEFAULT_REGION` if you are not using `ap-south-1`.
4. Push to the default branch and watch the pipeline.

For a stronger setup, replace the static keys with GitLab OIDC and an IAM role that GitLab can assume.

### Push to GitLab

```bash
cd aws-terraform-devops-project
git init
git add .
git commit -m "Add AWS Terraform DevOps project"
git branch -M main
git remote add origin https://gitlab.com/<your-user>/aws-terraform-devops-project.git
git push -u origin main
```

## Monitoring and alerts

```mermaid
flowchart LR
    EC2["EC2 servers + CloudWatch Agent"] -->|"CPU, memory, disk"| CW["CloudWatch metrics"]
    EC2 -->|"NGINX access and error logs"| LG["CloudWatch Logs"]
    ALB["Load balancer"] -->|"5xx errors, unhealthy hosts"| CW
    RDS[("RDS")] -->|"CPU, storage, connections"| CW
    CW --> AL["CloudWatch alarms"]
    AL --> SNS["SNS topic"]
    SNS --> M["Email to alert_email"]
```

| Alarm | Triggers when |
|---|---|
| app-cpu-high | Average server CPU is above 80% for 10 minutes |
| app-memory-high | Average server memory is above 80% for 10 minutes |
| alb-5xx | More than 10 server errors from the load balancer in 5 minutes |
| unhealthy-hosts | Any target fails health checks for 3 minutes |
| db-cpu-high | Database CPU is above 80% for 10 minutes |
| db-storage-low | Database free storage is below 5 GiB |
| db-connections-high | More than 80 database connections for 10 minutes |

Logs are in the CloudWatch log group `/<project>-<env>/app`. VPC flow logs are in `/<project>-<env>/vpc-flow-logs`.

## Security

| Area | What is done |
|---|---|
| Network | Servers and database sit in private subnets. The database subnets have no route to the internet |
| Security groups | Internet to ALB only. ALB to app only. App to database only. No SSH port is open |
| Server access | AWS Systems Manager Session Manager instead of SSH keys |
| IAM | Server role has only SSM, CloudWatch agent and read access to one secret |
| Secrets | The database password is generated and stored by RDS in Secrets Manager. It is never in code or in Terraform variables |
| Encryption | Encrypted EBS volumes, encrypted RDS storage, encrypted S3 state bucket, encrypted DynamoDB lock table |
| Transport | HTTPS with TLS 1.3 policy when a domain is set. RDS forces SSL connections |
| Server hardening | IMDSv2 required, invalid HTTP headers dropped by the ALB |
| State | S3 versioning, public access blocked, insecure transport denied |
| Scanning | Trivy runs in the pipeline |
| Audit | VPC flow logs go to CloudWatch |

## Disaster recovery

Protection built in:

- RDS automated backups: 7 days in dev and staging, 14 days in prod
- Point-in-time restore to any second inside the retention window
- Prod database is Multi-AZ, so AWS fails over to a standby automatically
- Prod keeps a final snapshot if the database is ever destroyed
- Terraform state versions are kept in S3, so an older state can be restored
- The whole infrastructure can be rebuilt from this repository

### Restore the database to a point in time

```mermaid
flowchart TD
    A["Incident: data lost or corrupted"] --> B["Pick restore time before the incident"]
    B --> C["Restore to a NEW instance with the AWS CLI"]
    C --> D["Wait until the new instance is available"]
    D --> E["Check the data with psql"]
    E --> F{"Data correct?"}
    F -->|"No"| B
    F -->|"Yes"| G["Point the application to the new instance"]
    G --> H["Import the restored instance into Terraform or recreate from snapshot"]
    H --> I["Confirm app_url/health and alarms are green"]
```

Commands:

```bash
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier devops-prod-postgres \
  --target-db-instance-identifier devops-prod-postgres-restore \
  --restore-time 2026-01-15T10:30:00Z \
  --db-subnet-group-name devops-prod-db-subnets \
  --vpc-security-group-ids <db_security_group_id> \
  --no-publicly-accessible

aws rds wait db-instance-available \
  --db-instance-identifier devops-prod-postgres-restore
```

Restoring from the latest snapshot instead:

```bash
aws rds describe-db-snapshots --db-instance-identifier devops-prod-postgres

aws rds restore-db-instance-from-db-snapshot \
  --db-instance-identifier devops-prod-postgres-restore \
  --db-snapshot-identifier <snapshot_id> \
  --db-subnet-group-name devops-prod-db-subnets \
  --vpc-security-group-ids <db_security_group_id>
```

### Test the restore (do this regularly)

1. Restore the latest backup to a temporary instance as shown above.
2. Connect through a server with Session Manager and run a simple query.
3. Record how long the restore took. This is your measured recovery time.
4. Delete the temporary instance:

```bash
aws rds delete-db-instance \
  --db-instance-identifier devops-prod-postgres-restore \
  --skip-final-snapshot
```

### Other failure cases

| Failure | Recovery |
|---|---|
| One server dies | Auto Scaling replaces it automatically |
| One availability zone fails | The ALB uses the other zone. Multi-AZ RDS fails over (prod) |
| Bad Terraform change | Revert the commit and run the pipeline again |
| Corrupted state file | Restore the previous version of the file from the versioned S3 bucket |
| Whole region lost | Run this code with another `aws_region` and restore a snapshot copied to that region |

## Cost

These resources cost money while they exist, even if nobody uses them:

| Resource | Notes |
|---|---|
| NAT Gateway | Charged per hour plus data. The largest idle cost. Prod uses one per AZ |
| Application Load Balancer | Charged per hour |
| RDS | Charged per hour. Multi-AZ doubles it |
| EC2 | Charged per hour per server |
| Elastic IP | Charged for the NAT address |

Keep costs low:

- Start with `dev` only. It uses one NAT Gateway, one `t3.micro` server and a small single-AZ database
- Run `terraform destroy` as soon as testing is done
- Check the AWS Billing console after the first day
- This project uses EC2 Auto Scaling instead of EKS to avoid the EKS control plane cost

## How the modules fit together

```mermaid
flowchart TD
    VPC["vpc"] --> SEC["security"]
    VPC --> ALB["alb"]
    SEC --> ALB
    VPC --> RDS["rds"]
    SEC --> RDS
    RDS --> IAM["iam"]
    IAM --> EC2["ec2"]
    ALB --> EC2
    SEC --> EC2
    RDS --> EC2
    ACM["acm (optional)"] --> ALB
    ALB --> R53["route53 (optional)"]
    EC2 --> MON["monitoring"]
    ALB --> MON
    RDS --> MON
```

## Verify the project

```bash
python scripts/verify_project.py
```

The script checks that:

- every required file exists
- there are no comments in any Terraform or Python file
- the README files have the required sections and flowcharts
- dev, staging and prod use identical code
- key security settings are present
- `fmt`, `init`, `validate` and `terraform test` pass for every stack (when `terraform` or `tofu` is installed)

Use `--skip-tools` to run only the static checks.

The `terraform test` runs use a mocked AWS provider, so they need no AWS credentials and create nothing.

## Interview explanation

"I built a production-style 3-tier infrastructure on AWS using Terraform. I split it into reusable modules for the VPC, security groups, load balancer, database, IAM, Auto Scaling servers and monitoring, and I deploy dev, staging and prod from the same code with different variable files. State is stored remotely in an encrypted, versioned S3 bucket with DynamoDB locking. Servers run in private subnets behind an Application Load Balancer and scale on CPU. The RDS PostgreSQL database is encrypted, private and only reachable from the application security group, and its password lives in Secrets Manager. GitLab CI/CD runs fmt, validate, Terraform tests, a Trivy security scan and plan on every change, with manual approval for apply. I configured the CloudWatch agent for memory and logs, alarms for CPU, memory, errors and database health, and SNS email alerts. For disaster recovery I enabled automated backups with point-in-time restore, Multi-AZ in prod, and documented and tested the restore steps."

Questions you may be asked:

| Question | Short answer |
|---|---|
| Why modules? | Reuse, smaller blast radius and the same code in every environment |
| Why remote state and locking? | Teamwork and no two applies at the same time |
| Why private subnets? | Servers and database are not reachable from the internet |
| Why Secrets Manager? | No password in code or state variables, and RDS rotates it |
| Why a manual apply in CI? | A human reviews the plan before production changes |
| How do you scale? | Target tracking on average CPU in the Auto Scaling group |
| How do you recover the database? | Point-in-time restore to a new instance, verify, then switch the app |
| How could this be improved? | EKS, a WAF on the load balancer, OIDC for CI credentials, read replicas |

## Troubleshooting

| Problem | Fix |
|---|---|
| `Backend initialization required` | Run `terraform init` with the four `-backend-config` flags |
| `Error acquiring the state lock` | Another run is active. If it crashed, run `terraform force-unlock <id>` |
| ALB shows unhealthy targets | Wait 5 minutes for the user data script, then check `/var/log/cloud-init-output.log` through Session Manager |
| No alert emails | Confirm the SNS subscription email |
| `bucket already exists` | Change `project_name` in bootstrap |
| Cannot delete prod | Turn off deletion protection first and apply |
| Certificate stays pending | Check that `hosted_zone_id` belongs to `domain_name` |
