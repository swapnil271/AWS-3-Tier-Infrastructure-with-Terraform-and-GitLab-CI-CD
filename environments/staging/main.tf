provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

locals {
  name         = "${var.project_name}-${var.environment}"
  enable_https = var.domain_name != ""

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  name               = local.name
  vpc_cidr           = var.vpc_cidr
  single_nat_gateway = var.single_nat_gateway
}

module "security" {
  source = "../../modules/security"

  name     = local.name
  vpc_id   = module.vpc.vpc_id
  app_port = var.app_port
}

module "acm" {
  source = "../../modules/acm"
  count  = local.enable_https ? 1 : 0

  domain_name    = var.domain_name
  hosted_zone_id = var.hosted_zone_id
}

module "alb" {
  source = "../../modules/alb"

  name                = local.name
  vpc_id              = module.vpc.vpc_id
  public_subnet_ids   = module.vpc.public_subnet_ids
  security_group_id   = module.security.alb_sg_id
  target_port         = var.app_port
  enable_https        = local.enable_https
  certificate_arn     = local.enable_https ? module.acm[0].certificate_arn : ""
  deletion_protection = var.alb_deletion_protection
}

module "rds" {
  source = "../../modules/rds"

  name                    = local.name
  db_subnet_ids           = module.vpc.private_db_subnet_ids
  security_group_id       = module.security.db_sg_id
  instance_class          = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  max_allocated_storage   = var.db_max_allocated_storage
  multi_az                = var.db_multi_az
  backup_retention_period = var.db_backup_retention_days
  deletion_protection     = var.db_deletion_protection
  skip_final_snapshot     = var.db_skip_final_snapshot
}

module "iam" {
  source = "../../modules/iam"

  name          = local.name
  db_secret_arn = module.rds.master_user_secret_arn
}

module "ec2" {
  source = "../../modules/ec2"

  name                  = local.name
  private_subnet_ids    = module.vpc.private_app_subnet_ids
  security_group_id     = module.security.app_sg_id
  instance_profile_name = module.iam.instance_profile_name
  target_group_arns     = [module.alb.target_group_arn]
  instance_type         = var.instance_type
  min_size              = var.asg_min_size
  max_size              = var.asg_max_size
  desired_capacity      = var.asg_desired_capacity
  app_port              = var.app_port
  db_host               = module.rds.address
  db_secret_arn         = module.rds.master_user_secret_arn
  tags                  = local.tags
}

module "route53" {
  source = "../../modules/route53"
  count  = local.enable_https ? 1 : 0

  domain_name    = var.domain_name
  hosted_zone_id = var.hosted_zone_id
  alb_dns_name   = module.alb.dns_name
  alb_zone_id    = module.alb.zone_id
}

module "monitoring" {
  source = "../../modules/monitoring"

  name                    = local.name
  alert_email             = var.alert_email
  asg_name                = module.ec2.asg_name
  alb_arn_suffix          = module.alb.arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix
  db_instance_id          = module.rds.identifier
}
