environment  = "staging"
project_name = "devops"
alert_email  = "devops-alerts@example.com"
vpc_cidr     = "10.20.0.0/16"

single_nat_gateway   = true
instance_type        = "t3.small"
asg_min_size         = 2
asg_max_size         = 3
asg_desired_capacity = 2

db_instance_class        = "db.t3.small"
db_multi_az              = false
db_backup_retention_days = 7
db_deletion_protection   = false
db_skip_final_snapshot   = true
alb_deletion_protection  = false
