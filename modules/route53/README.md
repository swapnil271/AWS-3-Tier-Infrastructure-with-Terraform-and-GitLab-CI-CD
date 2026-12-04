# route53

Optional. Creates the DNS alias record that points your domain to the load balancer.

Used only when `domain_name` is set in the environment.

## Flow

```mermaid
flowchart LR
    U["app.example.com"] --> R["Route 53 alias record"]
    R --> A["Load balancer"]
```

## Inputs

| Name | Description |
|---|---|
| domain_name | Domain name |
| hosted_zone_id | Route 53 zone |
| alb_dns_name | Load balancer DNS name |
| alb_zone_id | Load balancer zone id |

## Outputs

`fqdn`
