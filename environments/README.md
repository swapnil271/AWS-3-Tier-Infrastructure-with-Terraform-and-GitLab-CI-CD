# environments

Each environment is a separate Terraform root. They use the same modules and the same code. Only `terraform.tfvars` and the state key are different.

| Setting | dev | staging | prod |
|---|---|---|---|
| VPC CIDR | 10.10.0.0/16 | 10.20.0.0/16 | 10.30.0.0/16 |
| NAT Gateways | 1 | 1 | 1 per AZ |
| Server type | t3.micro | t3.small | t3.small |
| Servers (min, max) | 1 to 2 | 2 to 3 | 2 to 6 |
| Database | db.t3.micro | db.t3.small | db.t3.medium |
| Database Multi-AZ | No | No | Yes |
| Backup days | 7 | 7 | 14 |
| Deletion protection | Off | Off | On |
| Final snapshot | Skipped | Skipped | Kept |

## Files in each environment

| File | Purpose |
|---|---|
| terraform.tf | Terraform and provider versions, S3 backend |
| main.tf | Calls the modules |
| variables.tf | Input variables with validation |
| terraform.tfvars | Values for this environment |
| outputs.tf | URL, database address, secret, topic |
| tests/ | Terraform tests with a mocked AWS provider |

## Flow

```mermaid
flowchart LR
    T["terraform.tfvars"] --> M["main.tf"]
    V["variables.tf"] --> M
    M --> MOD["modules/*"]
    MOD --> AWS["AWS resources"]
    M --> O["outputs.tf"]
    S["terraform.tf backend"] --> ST["S3 state + DynamoDB lock"]
    M --> ST
```
