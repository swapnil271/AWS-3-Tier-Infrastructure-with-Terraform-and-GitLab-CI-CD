variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC id"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet ids for the load balancer"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group attached to the load balancer"
  type        = string
}

variable "target_port" {
  description = "Port of the application instances"
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "Path used for target health checks"
  type        = string
  default     = "/health"
}

variable "enable_https" {
  description = "Create an HTTPS listener and redirect HTTP to HTTPS"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "ACM certificate arn used by the HTTPS listener"
  type        = string
  default     = ""
}

variable "deletion_protection" {
  description = "Protect the load balancer from deletion"
  type        = bool
  default     = false
}
