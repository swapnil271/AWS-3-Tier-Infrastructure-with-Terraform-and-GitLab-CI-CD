output "asg_name" {
  description = "Auto Scaling group name"
  value       = aws_autoscaling_group.app.name
}

output "launch_template_id" {
  description = "Launch template id"
  value       = aws_launch_template.app.id
}

output "log_group_name" {
  description = "CloudWatch log group of the application"
  value       = aws_cloudwatch_log_group.app.name
}
