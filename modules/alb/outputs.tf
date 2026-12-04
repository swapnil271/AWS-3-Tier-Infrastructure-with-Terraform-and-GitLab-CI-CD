output "dns_name" {
  description = "Load balancer DNS name"
  value       = aws_lb.this.dns_name
}

output "zone_id" {
  description = "Load balancer hosted zone id"
  value       = aws_lb.this.zone_id
}

output "arn_suffix" {
  description = "Load balancer arn suffix for CloudWatch"
  value       = aws_lb.this.arn_suffix
}

output "target_group_arn" {
  description = "Target group arn"
  value       = aws_lb_target_group.app.arn
}

output "target_group_arn_suffix" {
  description = "Target group arn suffix for CloudWatch"
  value       = aws_lb_target_group.app.arn_suffix
}
