variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "db_subnet_ids" {
  description = "Private database subnet ids"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group attached to the database"
  type        = string
}

variable "engine_version" {
  description = "PostgreSQL engine version"
  type        = string
  default     = "16"
}

variable "parameter_group_family" {
  description = "Parameter group family matching the engine version"
  type        = string
  default     = "postgres16"
}

variable "instance_class" {
  description = "Database instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Initial storage in GiB"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum autoscaled storage in GiB"
  type        = number
  default     = 100
}

variable "db_name" {
  description = "Name of the initial database"
  type        = string
  default     = "appdb"
}

variable "username" {
  description = "Master username"
  type        = string
  default     = "appadmin"
}

variable "multi_az" {
  description = "Create a standby in another availability zone"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Days to keep automated backups"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Protect the database from deletion"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot when the database is destroyed"
  type        = bool
  default     = true
}
