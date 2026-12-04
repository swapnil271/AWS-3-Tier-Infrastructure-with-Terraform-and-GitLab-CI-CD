# iam

Creates the role the application servers run with. It follows least privilege.

## Permissions

| Permission | Why |
|---|---|
| AmazonSSMManagedInstanceCore | Shell access through Session Manager |
| CloudWatchAgentServerPolicy | Send memory metrics and logs |
| Read one Secrets Manager secret | Read the database password |

## Flow

```mermaid
flowchart LR
    S["EC2 server"] --> P["Instance profile"]
    P --> R["IAM role"]
    R --> A["SSM"]
    R --> B["CloudWatch agent"]
    R --> C["One database secret"]
```

## Inputs

| Name | Description |
|---|---|
| name | Name prefix |
| db_secret_arn | The only secret the servers may read |

## Outputs

`instance_profile_name`, `role_arn`
