# prod environment

Highest availability and protection.

| Setting | Value |
|---|---|
| VPC CIDR | 10.30.0.0/16 |
| NAT Gateways | 1 per availability zone |
| Servers | 2 to 6 x t3.small |
| Database | db.t3.medium, Multi-AZ, 14 days of backups |
| Protection | Database and load balancer deletion protection on, final snapshot kept |
| State key | prod/terraform.tfstate |

## Flow

```mermaid
flowchart LR
    A["apply staging succeeded"] --> B["Review prod plan"]
    B --> C["Manual apply in GitLab"]
    C --> D["Check alarms and app_url/health"]
```

## Destroying prod

1. Set `db_deletion_protection = false` and `alb_deletion_protection = false`
2. Run `terraform apply`
3. Run `terraform destroy`

A final database snapshot is kept so the data can be restored.
