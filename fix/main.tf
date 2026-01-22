terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = "user-api"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Security    = "Enhanced"
    }
  }
}

# ============================================
# Variables
# ============================================
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "allowed_cidr_blocks" {
  description = "Allowed CIDR blocks for access (e.g., office IPs, VPN)"
  type        = list(string)
  default = [
    "10.0.0.0/8",      # Internal network
    "203.0.113.0/24"   # Office IP (example)
  ]
}

variable "vpc_id" {
  description = "VPC ID where resources will be created"
  type        = string
}

# ============================================
# WAF Web ACL для захисту від атак
# ============================================
resource "aws_wafv2_web_acl" "user_api" {
  name  = "user-api-waf"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  # Rule 1: Rate limiting для захисту від DDoS
  rule {
    name     = "RateLimitRule"
    priority = 1

    action {
      block {
        custom_response {
          response_code = 429
        }
      }
    }

    statement {
      rate_based_statement {
        limit              = 2000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "RateLimitRule"
      sampled_requests_enabled   = true
    }
  }

  # Rule 2: AWS Managed Rules - Core Rule Set
  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSManagedRulesCommonRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  # Rule 3: Known Bad Inputs
  rule {
    name     = "AWSManagedRulesKnownBadInputsRuleSet"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSManagedRulesKnownBadInputsRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  # Rule 4: SQL Injection Protection
  rule {
    name     = "AWSManagedRulesSQLiRuleSet"
    priority = 4

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSManagedRulesSQLiRuleSetMetric"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "user-api-waf"
    sampled_requests_enabled   = true
  }

  tags = {
    Name = "user-api-waf"
  }
}

# ============================================
# Security Group для ALB (Application Load Balancer)
# ============================================
resource "aws_security_group" "alb" {
  name_prefix = "user-api-alb-"
  description = "Security group for User API ALB - restricted access"
  vpc_id      = var.vpc_id

  # Вхідний трафік лише з дозволених IP
  ingress {
    description = "HTTPS from trusted sources"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  # Вихідний трафік до ECS tasks
  egress {
    description     = "To User API tasks"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.user_api.id]
  }

  tags = {
    Name = "user-api-alb-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ============================================
# Security Group для User API (ECS/EKS tasks)
# ============================================
resource "aws_security_group" "user_api" {
  name_prefix = "user-api-"
  description = "Security group for User API - access only from ALB"
  vpc_id      = var.vpc_id

  # Вхідний трафік ЛИШЕ від ALB (не 0.0.0.0/0!)
  ingress {
    description     = "HTTPS from ALB only"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # Обмежений вихідний трафік
  egress {
    description = "HTTPS for external APIs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "DNS resolution"
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Database access (якщо потрібно)
  egress {
    description = "PostgreSQL to RDS"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]  # VPC CIDR
  }

  tags = {
    Name = "user-api-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ============================================
# VPC Flow Logs для аудиту мережевого трафіку
# ============================================
resource "aws_flow_log" "user_api" {
  iam_role_arn    = aws_iam_role.flow_log.arn
  log_destination = aws_cloudwatch_log_group.flow_log.arn
  traffic_type    = "ALL"
  vpc_id          = var.vpc_id

  tags = {
    Name = "user-api-vpc-flow-logs"
  }
}

resource "aws_cloudwatch_log_group" "flow_log" {
  name              = "/aws/vpc/user-api-flow-logs"
  retention_in_days = 30

  tags = {
    Name = "user-api-flow-logs"
  }
}

resource "aws_iam_role" "flow_log" {
  name = "user-api-flow-log-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "flow_log" {
  name = "user-api-flow-log-policy"
  role = aws_iam_role.flow_log.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# ============================================
# CloudWatch Alarms для моніторингу
# ============================================
resource "aws_cloudwatch_metric_alarm" "high_connection_count" {
  alarm_name          = "user-api-high-connection-count"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "ActiveConnectionCount"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 1000
  alarm_description   = "Alert when connection count is too high"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = aws_security_group.alb.id
  }
}

# ============================================
# Outputs
# ============================================
output "alb_security_group_id" {
  description = "ID of ALB security group"
  value       = aws_security_group.alb.id
}

output "user_api_security_group_id" {
  description = "ID of User API security group"
  value       = aws_security_group.user_api.id
}

output "waf_web_acl_id" {
  description = "ID of WAF Web ACL"
  value       = aws_wafv2_web_acl.user_api.id
}

output "waf_web_acl_arn" {
  description = "ARN of WAF Web ACL"
  value       = aws_wafv2_web_acl.user_api.arn
}
