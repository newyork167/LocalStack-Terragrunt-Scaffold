# Terragrunt AWS Infrastructure

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

This project uses Terragrunt to manage AWS infrastructure for both local development with LocalStack and production deployment.

## Project Structure

```
.
├── environments/                    # Environment-specific configurations
│   ├── local/                      # LocalStack environment
│   └── production/                 # Production environment
├── modules/                        # Terraform modules
│   ├── s3_buckets/                 # S3 buckets module
│   ├── sqs_queues/                 # SQS queues module
│   ├── lambda_functions/           # Lambda functions module
│   └── s3_notifications/           # S3 notifications module
├── terragrunt/                     # Terragrunt configurations
│   ├── local/                      # Local environment terragrunt configs
│   └── production/                 # Production environment terragrunt configs
├── run_local.sh                    # Script to run local environment
├── run_production.sh               # Script to run production environment
└── test_localstack.py             # Test script for LocalStack
```

## Prerequisites

1. Install Terragrunt: https://terragrunt.gruntwork.io/docs/getting-started/install/
2. Install Terraform: https://learn.hashicorp.com/tutorials/terraform/install-cli
3. Install LocalStack: https://docs.localstack.cloud/getting-started/installation/
4. Install Python and boto3: `pip install boto3`
5. Install AWS CLI: https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html

## Local Development

1. Start LocalStack:
   ```
   localstack start
   ```

2. Run the local deployment script:
   ```
   chmod +x run_local.sh
   ./run_local.sh
   ```

This will:
- Apply the Terragrunt configuration for the local environment
- Run the test script that deletes all S3 contents, creates example.txt if needed, and uploads it to the S3 bucket

## Production Deployment

1. Update AWS credentials for production:
   ```
   aws configure
   ```

2. Run the production deployment script:
   ```
   chmod +x run_production.sh
   ./run_production.sh
   ```

This will:
- Show a plan of the changes to be applied
- Ask for confirmation before applying to production
- Apply the Terragrunt configuration for the production environment

## Notes

- Each environment (local and production) has its own configuration
- LocalStack configuration uses fake credentials and endpoints
- Production configuration uses real AWS credentials and services

## Testing

The `test_localstack.py` script will:
1. Delete all objects in the S3 bucket
2. Create example.txt if it doesn't exist
3. Upload example.txt to the S3 bucket

This demonstrates the full pipeline working with LocalStack.

## Infrastructure Diagram

To visualize how the different AWS resources connect together, see the [infrastructure diagram](docs/infrastructure-diagram.md) that shows the data flow between S3 buckets, SQS queues, and Lambda functions.

## Troubleshooting

If you encounter any issues with the Terragrunt setup:

1. Ensure that all include paths are correct
2. Terragrunt only supports a single level of includes, not nested includes
3. For local development, make sure LocalStack is running before applying
4. Check that your AWS credentials are properly configured for production

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
