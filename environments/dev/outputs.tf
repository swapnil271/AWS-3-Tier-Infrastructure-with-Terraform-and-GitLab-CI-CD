output "app_url" {
  description = "URL of the application"
  value       = local.enable_https ? "https://${var.domain_name}" : "http://${module.alb.dns_name}"
}

output "alb_dns_name" {
  description = "Load balancer DNS name"
  value       = module.alb.dns_name
}

output "vpc_id" {
  description = "VPC id"
  value       = module.vpc.vpc_id
}

output "asg_name" {
  description = "Auto Scaling group name"
  value       = module.ec2.asg_name
}

output "db_address" {
  description = "Database host name"
  value       = module.rds.address
}

output "db_identifier" {
  description = "Database instance identifier"
  value       = module.rds.identifier
}

output "db_secret_arn" {
  description = "Secrets Manager secret with the database master password"
  value       = module.rds.master_user_secret_arn
}

output "sns_topic_arn" {
  description = "SNS topic that receives alarm notifications"
  value       = module.monitoring.sns_topic_arn
}
