# vpc

Builds the network.

## What it creates

- VPC with DNS enabled
- 2 public subnets, 2 private application subnets, 2 private database subnets (one of each per availability zone)
- Internet Gateway for the public subnets
- NAT Gateway (one shared, or one per AZ) so private servers can reach the internet for updates
- Route tables. Database subnets have no route to the internet
- Locked default security group
- VPC flow logs to CloudWatch

## Flow

```mermaid
flowchart TD
    IGW["Internet Gateway"] --> PUB["Public subnets"]
    PUB --> NAT["NAT Gateway"]
    NAT --> APP["Private application subnets"]
    APP --> DB["Private database subnets (no internet route)"]
```

## Inputs

| Name | Description | Default |
|---|---|---|
| name | Name prefix | required |
| vpc_cidr | VPC CIDR | required |
| az_count | Number of AZs | 2 |
| single_nat_gateway | One shared NAT | true |
| flow_log_retention_days | Flow log retention | 14 |

## Outputs

`vpc_id`, `azs`, `public_subnet_ids`, `private_app_subnet_ids`, `private_db_subnet_ids`, `nat_gateway_ids`
