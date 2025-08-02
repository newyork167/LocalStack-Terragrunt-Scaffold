#!/bin/bash

export AWS_ACCESS_KEY_ID=LKIAQAAAAAAADDU4NSHE
export AWS_SECRET_ACCESS_KEY=4rB+XVp1Gg+QFMoc0UUe0FB80vgi6acZILpt8OIe
awslocal sts get-caller-identity

# Change to the local terragrunt directory
cd terragrunt/local

# Run terragrunt apply for all modules
echo "Applying terragrunt configuration for local environment..."
terragrunt apply --all --non-interactive

if [ $? -ne 0 ]; then
  echo "Terragrunt apply failed. Exiting."
  exit 1
fi

echo "Terragrunt apply completed successfully."

# Go back to project root
cd ../../

# Run the test script
echo "Running test script..."
python test_localstack.py

if [ $? -ne 0 ]; then
  echo "Python test script failed. Exiting."
  exit 1
fi

echo "Local deployment and testing completed successfully!"
