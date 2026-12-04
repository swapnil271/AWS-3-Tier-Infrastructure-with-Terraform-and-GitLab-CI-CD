variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "alert_email" {
  description = "Email address that receives alarm notifications"
  type        = string
}

variable "asg_name" {
  description = "Auto Scaling group name"
  type        = string
}

variable "alb_arn_suffix" {
  description = "Load balancer arn suffix"
  type        = string
}

variable "target_group_arn_suffix" {
  description = "Target group arn suffix"
  type        = string
}

variable "db_instance_id" {
  description = "Database instance identifier"
  type        = string
}

variable "cpu_threshold" {
  description = "CPU percent that triggers an alarm"
  type        = number
  default     = 80
}

variable "memory_threshold" {
  description = "Memory percent that triggers an alarm"
  type        = number
  default     = 80
}

variable "db_free_storage_bytes" {
  description = "Free database storage in bytes below which an alarm triggers"
  type        = number
  default     = 5368709120
}

variable "db_connections_threshold" {
  description = "Database connection count that triggers an alarm"
  type        = number
  default     = 80
}
