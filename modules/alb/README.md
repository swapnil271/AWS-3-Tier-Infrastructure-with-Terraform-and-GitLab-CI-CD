# alb

Creates the Application Load Balancer that receives all user traffic.

## What it creates

- Internet-facing load balancer in the public subnets
- Target group with a health check on `/health`
- Without HTTPS: one HTTP listener that forwards to the servers
- With HTTPS: an HTTPS listener (TLS 1.3 policy) and an HTTP listener that redirects to HTTPS

## Flow

```mermaid
flowchart TD
    U["User"] --> L80["Listener 80"]
    L80 -->|"enable_https = false"| TG["Target group"]
    L80 -->|"enable_https = true"| R["Redirect to 443"]
    R --> L443["Listener 443 with ACM certificate"]
    L443 --> TG
    TG --> S["Healthy servers only"]
```

## Inputs

| Name | Description | Default |
|---|---|---|
| name | Name prefix | required |
| vpc_id | VPC id | required |
| public_subnet_ids | Subnets for the load balancer | required |
| security_group_id | Load balancer security group | required |
| target_port | Server port | 80 |
| health_check_path | Health check path | /health |
| enable_https | Create HTTPS listener | false |
| certificate_arn | ACM certificate | empty |
| deletion_protection | Protect from deletion | false |

## Outputs

`dns_name`, `zone_id`, `arn_suffix`, `target_group_arn`, `target_group_arn_suffix`
