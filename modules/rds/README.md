# rds

Creates the PostgreSQL database in the private database subnets.

## What it does

- Storage encrypted, not publicly accessible
- Master password generated and stored by RDS in Secrets Manager
- SSL forced through a parameter group
- Automated backups and a maintenance window
- Optional Multi-AZ standby
- PostgreSQL and upgrade logs sent to CloudWatch
- Storage grows automatically up to a limit

## Flow

```mermaid
flowchart TD
    A["Private DB subnets"] --> B["RDS PostgreSQL"]
    B --> C["Daily backups"]
    B --> D["Secrets Manager password"]
    B -->|"multi_az = true"| E["Standby in second AZ"]
    B --> F["Logs to CloudWatch"]
```

## Inputs

| Name | Description | Default |
|---|---|---|
| name | Name prefix | required |
| db_subnet_ids | Database subnets | required |
| security_group_id | Database security group | required |
| engine_version | PostgreSQL version | 16 |
| parameter_group_family | Parameter group family | postgres16 |
| instance_class | Instance size | db.t3.micro |
| allocated_storage | Starting GiB | 20 |
| max_allocated_storage | Maximum GiB | 100 |
| multi_az | Standby in another AZ | false |
| backup_retention_period | Backup days | 7 |
| deletion_protection | Protect from deletion | false |
| skip_final_snapshot | Skip final snapshot | true |

## Outputs

`identifier`, `address`, `port`, `db_name`, `master_user_secret_arn`
