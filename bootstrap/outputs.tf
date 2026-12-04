output "state_bucket_name" {
  description = "S3 bucket that stores Terraform state"
  value       = aws_s3_bucket.state.id
}

output "lock_table_name" {
  description = "DynamoDB table used for state locking"
  value       = aws_dynamodb_table.lock.name
}

output "backend_config_flags" {
  description = "Flags to pass to terraform init in every environment"
  value       = "-backend-config=bucket=${aws_s3_bucket.state.id} -backend-config=region=${var.aws_region} -backend-config=dynamodb_table=${aws_dynamodb_table.lock.name} -backend-config=encrypt=true"
}
