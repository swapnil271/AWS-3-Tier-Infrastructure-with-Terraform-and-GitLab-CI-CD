output "vpc_id" {
  description = "VPC id"
  value       = aws_vpc.this.id
}

output "azs" {
  description = "Availability zones in use"
  value       = local.azs
}

output "public_subnet_ids" {
  description = "Public subnet ids"
  value       = aws_subnet.public[*].id
}

output "private_app_subnet_ids" {
  description = "Private application subnet ids"
  value       = aws_subnet.private_app[*].id
}

output "private_db_subnet_ids" {
  description = "Private database subnet ids"
  value       = aws_subnet.private_db[*].id
}

output "nat_gateway_ids" {
  description = "NAT Gateway ids"
  value       = aws_nat_gateway.this[*].id
}
