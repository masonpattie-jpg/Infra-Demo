# Infra-Demo baseline (goes on the main branch as main.tf).
#
# Demo material only. Never run "terraform apply" on this.
# The resources below carry known misconfigurations on purpose,
# so the first Aikido scan has a backlog to show.

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

variable "vpc_id" {
  description = "VPC that the demo services run in"
  type        = string
  default     = "vpc-0demo0000000000000"
}

variable "subnet_id" {
  description = "Private subnet for the demo services"
  type        = string
  default     = "subnet-0demo000000000000"
}

# --- Backlog finding 1: unencrypted disk (AutoFix candidate) -----------------

resource "aws_ebs_volume" "reports_data" {
  availability_zone = "us-east-1a"
  size              = 50
  encrypted         = false

  tags = {
    Name    = "reports-data"
    service = "reports"
  }
}

# --- Backlog finding 2: public, unencrypted database --------------------------

resource "aws_db_instance" "orders" {
  identifier                  = "orders-db"
  engine                      = "postgres"
  engine_version              = "15"
  instance_class              = "db.t3.micro"
  allocated_storage           = 20
  username                    = "orders_admin"
  manage_master_user_password = true
  publicly_accessible         = true
  storage_encrypted           = false
  skip_final_snapshot         = true

  tags = {
    service = "orders"
  }
}

# --- Target for the custom rule in beat 5 -------------------------------------
# A monitored Lambda function with no "service" tag.

resource "aws_iam_role" "metrics_collector" {
  name = "metrics-collector"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_lambda_function" "metrics_collector" {
  function_name = "metrics-collector"
  role          = aws_iam_role.metrics_collector.arn
  handler       = "index.handler"
  runtime       = "python3.12"
  filename      = "build/metrics_collector.zip"

  tags = {
    type = "monitored"
  }
}
