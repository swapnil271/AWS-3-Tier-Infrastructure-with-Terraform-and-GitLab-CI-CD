variable "domain_name" {
  description = "Domain name for the certificate"
  type        = string
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone id used for DNS validation"
  type        = string
}
