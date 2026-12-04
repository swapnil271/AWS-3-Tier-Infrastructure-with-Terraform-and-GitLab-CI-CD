# staging environment

A production-like copy used to test changes before prod.

| Setting | Value |
|---|---|
| VPC CIDR | 10.20.0.0/16 |
| NAT Gateways | 1 shared |
| Servers | 2 to 3 x t3.small |
| Database | db.t3.small, single AZ, 7 days of backups |
| Protection | Off, no final snapshot |
| State key | staging/terraform.tfstate |

## Flow

```mermaid
flowchart LR
    A["Change merged"] --> B["apply dev"]
    B --> C["apply staging"]
    C --> D["Test the application"]
    D --> E["Approve prod"]
```

## Commands

```bash
terraform init -backend-config="bucket=<bucket>" -backend-config="region=ap-south-1" -backend-config="dynamodb_table=<table>" -backend-config="encrypt=true"
terraform plan -out=tfplan
terraform apply tfplan
```
