# monitoring

Creates the alarms and the email notification channel.

## Alarms

| Alarm | Metric |
|---|---|
| app-cpu-high | Server CPU |
| app-memory-high | Server memory from the CloudWatch agent |
| alb-5xx | Load balancer 5xx errors |
| unhealthy-hosts | Targets failing health checks |
| db-cpu-high | Database CPU |
| db-storage-low | Database free storage |
| db-connections-high | Database connections |

## Flow

```mermaid
flowchart LR
    M["Metrics"] --> A["Alarm in ALARM state"]
    A --> T["SNS topic"]
    T --> E["Email"]
    A -->|"back to OK"| T
```

After the first apply, confirm the subscription in the email AWS sends.

## Inputs

| Name | Description | Default |
|---|---|---|
| name | Name prefix | required |
| alert_email | Email for alerts | required |
| asg_name | Auto Scaling group | required |
| alb_arn_suffix | Load balancer suffix | required |
| target_group_arn_suffix | Target group suffix | required |
| db_instance_id | Database identifier | required |
| cpu_threshold | CPU alarm percent | 80 |
| memory_threshold | Memory alarm percent | 80 |
| db_free_storage_bytes | Low storage bytes | 5368709120 |
| db_connections_threshold | Connection alarm count | 80 |

## Outputs

`sns_topic_arn`
