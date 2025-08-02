# Local environment configuration

locals {
  environment = "local"
  aws_account_id = "000000000000"  # LocalStack default
  is_localstack = true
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
    # LocalStack configuration
    access_key = "test"
    secret_key = "test"
    region     = "us-east-1"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    s3_use_path_style = true

    endpoints {
      s3 = "https://localhost.localstack.cloud:4566"
      sqs = "https://localhost.localstack.cloud:4566"
      lambda = "https://localhost.localstack.cloud:4566"
      iam = "https://localhost.localstack.cloud:4566"
    }
  }
EOF
}
