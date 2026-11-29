terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

variable "alb_arn" {
  description = "Existing SkyBook Application Load Balancer ARN"
  type        = string
}

resource "aws_wafv2_web_acl" "skybook" {
  name        = "skybook-alb-waf"
  description = "AWS WAF protection for SkyBook ALB"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  # Rate limit: block IPs exceeding 1000 requests per 5 minutes.
  rule {
    name     = "SkyBookRateLimit"
    priority = 0

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit                 = 1000
        aggregate_key_type    = "IP"
        evaluation_window_sec = 300
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "SkyBookRateLimit"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSCommonRuleSet"
    priority = 10

    override_action {
      count {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSCommonRuleSet"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSKnownBadInputs"
    priority = 20

    override_action {
      count {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSKnownBadInputs"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSSQLiRuleSet"
    priority = 30

    override_action {
      count {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSSQLiRuleSet"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSIPReputation"
    priority = 40

    override_action {
      count {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSIPReputation"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "SkyBookALBWAF"
    sampled_requests_enabled   = true
  }

  tags = {
    Project     = "SkyBook"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}

resource "aws_wafv2_web_acl_association" "skybook" {
  resource_arn = var.alb_arn
  web_acl_arn  = aws_wafv2_web_acl.skybook.arn
}

output "web_acl_arn" {
  value = aws_wafv2_web_acl.skybook.arn
}

output "web_acl_id" {
  value = aws_wafv2_web_acl.skybook.id
}
