# Production environment configuration

locals {
  environment = "production"
  aws_account_id = "PRODUCTION_ACCOUNT_ID"  # Replace with actual production account ID
  is_localstack = false
}

inputs = {
  environment = local.environment
  aws_account_id = local.aws_account_id
  is_localstack = local.is_localstack
}

generate "provider" {
  path      = "provider_generated.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
  terraform {
    required_providers {
      aws = {
        source  = "hashicorp/aws"
        version = "~> 5.0"
      }
    }
    required_version = ">= 1.0"
  }

  provider "aws" {
    # Production configuration
    region = "us-east-1"
  }
EOF
}
