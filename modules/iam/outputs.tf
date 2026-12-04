output "instance_profile_name" {
  description = "Instance profile attached to application servers"
  value       = aws_iam_instance_profile.app.name
}

output "role_arn" {
  description = "Application role arn"
  value       = aws_iam_role.app.arn
}
