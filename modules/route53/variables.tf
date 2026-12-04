variable "domain_name" {
  description = "Domain name that points to the load balancer"
  type        = string
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone id"
  type        = string
}

variable "alb_dns_name" {
  description = "Load balancer DNS name"
  type        = string
}

variable "alb_zone_id" {
  description = "Load balancer hosted zone id"
  type        = string
}
