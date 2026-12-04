# dev environment

Smallest and cheapest setup for learning and testing. Destroy it when you finish.

| Setting | Value |
|---|---|
| VPC CIDR | 10.10.0.0/16 |
| NAT Gateways | 1 shared |
| Servers | 1 to 2 x t3.micro |
| Database | db.t3.micro, single AZ, 7 days of backups |
| Protection | Off, no final snapshot |
| State key | dev/terraform.tfstate |

## Flow

```mermaid
flowchart LR
    A["terraform init with backend config"] --> B["terraform plan"]
    B --> C["terraform apply"]
    C --> D["curl app_url/health"]
    D --> E["terraform destroy"]
```

## Commands

```bash
terraform init -backend-config="bucket=<bucket>" -backend-config="region=ap-south-1" -backend-config="dynamodb_table=<table>" -backend-config="encrypt=true"
terraform plan -out=tfplan
terraform apply tfplan
terraform output app_url
terraform destroy
```
