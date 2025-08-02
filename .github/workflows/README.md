# GitHub Workflows

This directory contains GitHub Actions workflows for automating CI/CD processes.

## Available Workflows

### Pull Request Validation (`pull-request.yml`)

Triggered on pull requests to the `main` branch that modify infrastructure code.

**Features:**
- Terraform format checking
- Infrastructure validation using Terragrunt
- LocalStack-based testing
- Plan generation and summary as PR comment

### Production Deployment (`deploy-production.yml`)

Triggered automatically on merge to `main` branch or manually via workflow dispatch.

**Features:**
- Infrastructure validation
- Terraform plan generation
- Protected deployment to production environment
- Slack notifications for deployment status

## Required Secrets

To use these workflows, you need to configure the following secrets in your GitHub repository:

- `AWS_ACCESS_KEY_ID`: AWS access key for deployment
- `AWS_SECRET_ACCESS_KEY`: AWS secret key for deployment
- `AWS_REGION`: AWS region for deployment (e.g., `us-east-1`)
- `SLACK_WEBHOOK_URL`: Webhook URL for Slack notifications

## Environment Protection

The production environment has protection rules that require approval before deployment. This adds an extra layer of safety for production deployments.

## Manual Triggering

To manually trigger a production deployment:

1. Go to the Actions tab in your GitHub repository
2. Select the "Deploy to Production" workflow
3. Click "Run workflow"
4. Enter "yes" in the confirmation field to proceed
5. Click "Run workflow" to start the deployment
