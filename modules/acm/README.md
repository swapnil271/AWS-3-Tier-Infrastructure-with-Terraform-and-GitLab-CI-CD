# acm

Optional. Creates a free HTTPS certificate and proves domain ownership through DNS.

Used only when `domain_name` is set in the environment.

## Flow

```mermaid
flowchart LR
    A["Request certificate"] --> B["Create DNS validation record in Route 53"]
    B --> C["Wait for ACM to validate"]
    C --> D["Certificate ARN to the load balancer"]
```

## Inputs

| Name | Description |
|---|---|
| domain_name | Domain for the certificate |
| hosted_zone_id | Route 53 zone used for validation |

## Outputs

`certificate_arn`
