# security

Creates three security groups that only allow the traffic each tier needs.

## Rules

| Group | Allows in | Allows out |
|---|---|---|
| alb | 80 and 443 from the internet | App port to the app group |
| app | App port from the alb group only | Everything (through NAT) |
| db | 5432 from the app group only | Nothing |

## Flow

```mermaid
flowchart LR
    I["Internet"] -->|"80, 443"| A["alb group"]
    A -->|"app port"| P["app group"]
    P -->|"5432"| D["db group"]
```

## Inputs

| Name | Description | Default |
|---|---|---|
| name | Name prefix | required |
| vpc_id | VPC id | required |
| app_port | Application port | 80 |
| db_port | Database port | 5432 |
| alb_ingress_cidrs | Who can reach the load balancer | 0.0.0.0/0 |

## Outputs

`alb_sg_id`, `app_sg_id`, `db_sg_id`
