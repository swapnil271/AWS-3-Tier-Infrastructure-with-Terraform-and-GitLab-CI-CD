environment  = "prod"
project_name = "devops"
alert_email  = "devops-alerts@example.com"
vpc_cidr     = "10.30.0.0/16"

single_nat_gateway   = false
instance_type        = "t3.small"
asg_min_size         = 2
asg_max_size         = 6
asg_desired_capacity = 2

db_instance_class        = "db.t3.medium"
db_max_allocated_storage = 200
db_multi_az              = true
db_backup_retention_days = 14
db_deletion_protection   = true
db_skip_final_snapshot   = false
alb_deletion_protection  = true
