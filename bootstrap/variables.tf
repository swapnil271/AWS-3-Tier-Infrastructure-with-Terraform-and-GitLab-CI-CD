variable "aws_region" {
  description = "AWS region for the state backend"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix used to name the state bucket and lock table"
  type        = string
  default     = "aws-devops"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.project_name))
    error_message = "project_name must be 3-30 characters of lowercase letters, numbers and hyphens."
  }
}

variable "noncurrent_version_days" {
  description = "Days to keep old versions of the state file"
  type        = number
  default     = 90
}
