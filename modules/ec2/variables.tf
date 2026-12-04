variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private application subnet ids"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group attached to the instances"
  type        = string
}

variable "instance_profile_name" {
  description = "Instance profile attached to the instances"
  type        = string
}

variable "target_group_arns" {
  description = "Load balancer target groups the instances register with"
  type        = list(string)
}

variable "ami_id" {
  description = "AMI id, empty means the latest Amazon Linux 2023"
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Root volume size in GiB"
  type        = number
  default     = 20
}

variable "min_size" {
  description = "Minimum number of instances"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of instances"
  type        = number
  default     = 3
}

variable "desired_capacity" {
  description = "Initial number of instances"
  type        = number
  default     = 1
}

variable "cpu_target" {
  description = "Average CPU percent the Auto Scaling group tries to hold"
  type        = number
  default     = 60
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
  default     = 80
}

variable "db_host" {
  description = "Database host name passed to the application"
  type        = string
}

variable "db_secret_arn" {
  description = "Secrets Manager secret with database credentials"
  type        = string
}

variable "log_retention_days" {
  description = "Days to keep application logs"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags added to instances and volumes"
  type        = map(string)
  default     = {}
}
