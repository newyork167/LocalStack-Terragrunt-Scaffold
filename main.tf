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
  access_key = "test"
  secret_key = "test"
  region     = "us-east-1"
  s3_use_path_style = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    s3 = "https://localhost.localstack.cloud:4566"
    sqs = "https://localhost.localstack.cloud:4566"
    lambda = "https://localhost.localstack.cloud:4566"
    iam = "https://localhost.localstack.cloud:4566"
  }
}
