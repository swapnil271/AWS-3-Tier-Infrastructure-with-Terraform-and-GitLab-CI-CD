mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
    }
  }

  mock_data "aws_ssm_parameter" {
    defaults = {
      insecure_value = "ami-0123456789abcdef0"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }

  mock_resource "aws_sns_topic" {
    defaults = {
      arn = "arn:aws:sns:ap-south-1:123456789012:mock-topic"
    }
  }

  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:ap-south-1:123456789012:log-group:mock"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_resource "aws_lb" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:ap-south-1:123456789012:loadbalancer/app/mock/1234567890abcdef"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/mock/1234567890abcdef"
    }
  }

  mock_resource "aws_acm_certificate" {
    defaults = {
      arn = "arn:aws:acm:ap-south-1:123456789012:certificate/00000000-0000-0000-0000-000000000000"
    }
  }

  mock_resource "aws_launch_template" {
    defaults = {
      id             = "lt-0123456789abcdef0"
      latest_version = 1
    }
  }

  mock_resource "aws_db_instance" {
    defaults = {
      master_user_secret = [
        {
          kms_key_id    = "alias/aws/secretsmanager"
          secret_arn    = "arn:aws:secretsmanager:ap-south-1:123456789012:secret:rds!db-mock"
          secret_status = "active"
        }
      ]
    }
  }
}

variables {
  environment = "staging"
  alert_email = "ops@example.com"
}

run "plan_uses_http_without_domain" {
  command = plan

  assert {
    condition     = length(module.vpc.azs) == 2
    error_message = "VPC must span two availability zones."
  }

  assert {
    condition     = length(module.acm) == 0 && length(module.route53) == 0
    error_message = "ACM and Route 53 must be skipped when domain_name is empty."
  }
}

run "plan_enables_https_with_domain" {
  command = plan

  variables {
    domain_name    = "app.example.com"
    hosted_zone_id = "Z0123456789ABCDEFGHIJ"
  }

  assert {
    condition     = length(module.acm) == 1 && length(module.route53) == 1
    error_message = "ACM and Route 53 must be created when domain_name is set."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "test"
  }

  expect_failures = [var.environment]
}

run "rejects_bad_email" {
  command = plan

  variables {
    alert_email = "not-an-email"
  }

  expect_failures = [var.alert_email]
}

run "requires_zone_for_domain" {
  command = plan

  variables {
    domain_name = "app.example.com"
  }

  expect_failures = [var.hosted_zone_id]
}
