variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name used as a prefix for resource names"
  type        = string
  default     = "devops"
}

variable "environment" {
  description = "Environment name"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "alert_email" {
  description = "Email address that receives CloudWatch alarm notifications"
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be a valid email address."
  }
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid CIDR block."
  }
}

variable "single_nat_gateway" {
  description = "Use one shared NAT Gateway to save cost"
  type        = bool
  default     = true
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
  default     = 80
}

variable "instance_type" {
  description = "EC2 instance type for application servers"
  type        = string
  default     = "t3.micro"
}

variable "asg_min_size" {
  description = "Minimum number of application servers"
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "Maximum number of application servers"
  type        = number
  default     = 2
}

variable "asg_desired_capacity" {
  description = "Initial number of application servers"
  type        = number
  default     = 1
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Initial database storage in GiB"
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Maximum autoscaled database storage in GiB"
  type        = number
  default     = 50
}

variable "db_multi_az" {
  description = "Run the database in two availability zones"
  type        = bool
  default     = false
}

variable "db_backup_retention_days" {
  description = "Days to keep automated database backups"
  type        = number
  default     = 7
}

variable "db_deletion_protection" {
  description = "Protect the database from deletion"
  type        = bool
  default     = false
}

variable "db_skip_final_snapshot" {
  description = "Skip the final snapshot when the database is destroyed"
  type        = bool
  default     = true
}

variable "alb_deletion_protection" {
  description = "Protect the load balancer from deletion"
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "Domain name for HTTPS, empty keeps the setup on HTTP"
  type        = string
  default     = ""
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone id, required when domain_name is set"
  type        = string
  default     = ""

  validation {
    condition     = var.hosted_zone_id != "" || var.domain_name == ""
    error_message = "hosted_zone_id is required when domain_name is set."
  }
}
