output "identifier" {
  description = "Database instance identifier"
  value       = aws_db_instance.this.identifier
}

output "address" {
  description = "Database host name"
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Database port"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Initial database name"
  value       = aws_db_instance.this.db_name
}

output "master_user_secret_arn" {
  description = "Secrets Manager secret that holds the master password"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
