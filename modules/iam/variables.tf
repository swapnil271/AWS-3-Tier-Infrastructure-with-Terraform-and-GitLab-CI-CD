variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "db_secret_arn" {
  description = "Secrets Manager secret the application may read"
  type        = string
}
