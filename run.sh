tflocal apply
if [ $? -ne 0 ]; then
  echo "Terraform apply failed. Exiting."
  exit 1
fi

echo "Terraform apply completed successfully."

python test_localstack.py

if [ $? -ne 0 ]; then
  echo "Python test script failed. Exiting."
  exit 1
fi
