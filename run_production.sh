#!/bin/bash

# Change to the production terragrunt directory
cd terragrunt/production

# Run terragrunt plan first to review changes
echo "Planning terragrunt configuration for production environment..."
terragrunt run-all plan

echo "Do you want to apply these changes to PRODUCTION? (yes/no)"
read confirmation

if [ "$confirmation" != "yes" ]; then
  echo "Deployment cancelled."
  exit 0
fi

# Run terragrunt apply for all modules
echo "Applying terragrunt configuration for production environment..."
terragrunt run-all apply

if [ $? -ne 0 ]; then
  echo "Terragrunt apply failed. Exiting."
  exit 1
fi

echo "Production deployment completed successfully!"
