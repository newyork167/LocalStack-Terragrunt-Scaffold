<h1 align="center">LocalStack Terragrunt Scaffold</h1>

<p align="center">
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License: MIT"></a>
  <a href="https://github.com/gruntwork-io/terragrunt"><img src="https://img.shields.io/badge/Terragrunt-Infrastructure%20as%20Code-blue" alt="Terragrunt"></a>
  <a href="https://www.terraform.io/"><img src="https://img.shields.io/badge/Terraform-1.0+-623CE4.svg?logo=terraform" alt="Terraform"></a>
  <a href="https://localstack.cloud/"><img src="https://img.shields.io/badge/LocalStack-Ready-brightgreen" alt="LocalStack Ready"></a>
  <a href="#"><img src="https://img.shields.io/badge/Category-Infrastructure%20as%20Code-orange" alt="Category: Infrastructure as Code"></a>
</p>

## Overview

This project uses Terragrunt to manage AWS infrastructure for both local development with LocalStack and production deployment. It implements infrastructure as code (IaC) principles to create a consistent, reproducible environment across development and production.

### Key Features

- **Multi-environment support**: Develop locally with LocalStack before deploying to production
- **Modular infrastructure**: Reusable Terraform modules for AWS resources
- **Automated testing**: Verify infrastructure works as expected
- **Local development**: Test your infrastructure without incurring AWS costs
- **Production safeguards**: Plan and confirm changes before applying to production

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
├── utilities/                      # Utility scripts
│   └── get_lambda_logs.sh         # Script to retrieve Lambda CloudWatch logs
├── run_local.sh                    # Script to run local environment
├── run_production.sh               # Script to run production environment
└── test_localstack.py             # Test script for LocalStack
```

## Prerequisites

### Required Software

1. **Terragrunt** (version 0.36.0 or higher): [Installation Guide](https://terragrunt.gruntwork.io/docs/getting-started/install/)
2. **Terraform** (version 1.0.0 or higher): [Installation Guide](https://learn.hashicorp.com/tutorials/terraform/install-cli)
3. **LocalStack** (version 0.14.0 or higher): [Installation Guide](https://docs.localstack.cloud/getting-started/installation/)
4. **Python** (version 3.8 or higher) with packages:
   ```
   pip install boto3 pytest
   ```
5. **AWS CLI** (version 2.0 or higher): [Installation Guide](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html)
6. **jq** (version 1.6 or higher): [Installation Guide](https://stedolan.github.io/jq/download/)

### AWS Account (For Production)

- AWS account with appropriate permissions
- AWS credentials configured locally

## Setup

```bash
# Clone the repository
git clone https://github.com/yourusername/terragrunt-aws-infrastructure.git
cd terragrunt-aws-infrastructure

# Install Python dependencies
pip install -r requirements.txt

# Make scripts executable
chmod +x run_local.sh run_production.sh utilities/get_lambda_logs.sh
```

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

### LocalStack Testing

The `test_localstack.py` script demonstrates the basic functionality of the infrastructure:

```bash
python test_localstack.py
```

This script will:
1. Delete all objects in the S3 bucket
2. Create example.txt if it doesn't exist
3. Upload example.txt to the S3 bucket
4. Download the file and verify its contents

This demonstrates the full pipeline working with LocalStack.

### Additional Tests

The `tests` directory contains additional tests to verify specific aspects of the infrastructure:

```bash
# Run a specific test
python tests/upload_and_verify_s3_localstack.py

# Run all tests with pytest
pytest tests/
```

## Architecture

### Overview

This project implements a serverless event-driven architecture using the following AWS services:

- **S3 Buckets**: Store objects and trigger events
- **SQS Queues**: Buffer messages between components
- **Lambda Functions**: Process events and perform business logic
- **CloudWatch Logs**: Store and monitor Lambda execution logs

### Infrastructure Diagram

To visualize how these AWS resources connect together, see the [infrastructure diagram](docs/infrastructure-diagram.md) that shows the data flow between S3 buckets, SQS queues, and Lambda functions.

### Data Flow

1. Files uploaded to S3 buckets trigger events
2. Events are sent to SQS queues
3. Lambda functions process messages from the queues
4. Lambda execution results are stored in CloudWatch Logs

## Troubleshooting

If you encounter any issues with the Terragrunt setup:

1. Ensure that all include paths are correct
2. Terragrunt only supports a single level of includes, not nested includes
3. For local development, make sure LocalStack is running before applying
4. Check that your AWS credentials are properly configured for production

## Utilities

### Lambda Logs

To view CloudWatch logs for a specific Lambda function in the LocalStack environment, use the provided utility script:

```bash
# Make the script executable
chmod +x utilities/get_lambda_logs.sh

# View logs for lambda1-local (default if no argument provided)
./utilities/get_lambda_logs.sh

# View logs for a specific lambda (e.g., lambda2-local)
./utilities/get_lambda_logs.sh 2
```

This script:
- Takes an optional Lambda number as an argument (defaults to 1)
- Finds the latest log stream for the specified Lambda function
- Retrieves and displays the logs in a formatted JSON output

### Invoking Lambda Functions

To manually invoke a Lambda function in the LocalStack environment:

```bash
# Invoke a Lambda with a test event
awslocal lambda invoke --function-name lambda1-local --payload '{ "key": "value" }' response.json

# View the response
cat response.json
```

## CI/CD Pipeline

This project includes a continuous integration and deployment pipeline that:

1. Runs automated tests on every pull request
2. Validates Terraform configurations
3. Creates a plan for review on pull requests
4. Applies changes to production environment on merge to main
5. Allows manual triggering of production deployment

### Workflows

- **Pull Request Validation**: Validates infrastructure changes and posts plan summary as a PR comment
- **Production Deployment**: Automatically deploys to production on merge to main branch

The production deployment workflow includes:
- Infrastructure validation
- Terraform plan generation
- Protected deployment to production environment
- Slack notifications for deployment status

See the [GitHub Actions workflows](.github/workflows) for implementation details.

## Contributing

Contributions are welcome! Here's how you can contribute to this project:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

Please make sure to update tests as appropriate and follow the existing code style.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
