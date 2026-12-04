output "alb_sg_id" {
  description = "Load balancer security group id"
  value       = aws_security_group.alb.id
}

output "app_sg_id" {
  description = "Application security group id"
  value       = aws_security_group.app.id
}

output "db_sg_id" {
  description = "Database security group id"
  value       = aws_security_group.db.id
}
