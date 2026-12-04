# ec2

Creates the application servers as an Auto Scaling group.

## What it does

- Launch template with the latest Amazon Linux 2023 image
- Encrypted root volume and IMDSv2 required
- Start-up script installs NGINX and the CloudWatch agent
- NGINX serves a page with the instance id and a `/health` endpoint
- Servers register with the load balancer target group
- Scales to keep average CPU near the target
- Rolling instance refresh when the launch template changes
- Log group for NGINX logs

## Flow

```mermaid
flowchart TD
    LT["Launch template"] --> ASG["Auto Scaling group in private subnets"]
    ASG --> I1["Server 1"]
    ASG --> I2["Server 2"]
    I1 --> U["User data: install NGINX and CloudWatch agent"]
    U --> H["/health returns 200"]
    H --> TG["Registered in target group"]
    CPU["Average CPU"] -->|"above target"| ASG
```

## Inputs

| Name | Description | Default |
|---|---|---|
| name | Name prefix | required |
| private_subnet_ids | Application subnets | required |
| security_group_id | App security group | required |
| instance_profile_name | IAM instance profile | required |
| target_group_arns | Target groups | required |
| ami_id | Custom AMI, empty for latest | empty |
| instance_type | Server size | t3.micro |
| min_size, max_size, desired_capacity | Group size | 1, 3, 1 |
| cpu_target | CPU target percent | 60 |
| app_port | Application port | 80 |
| db_host | Database host | required |
| db_secret_arn | Database secret | required |
| log_retention_days | Log retention | 30 |
| tags | Extra tags | empty |

## Outputs

`asg_name`, `launch_template_id`, `log_group_name`
