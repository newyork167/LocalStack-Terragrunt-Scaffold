#!/usr/bin/env python3

import boto3
import os

# Initialize boto3 client with localstack endpoint
s3_client = boto3.client(
    's3',
    endpoint_url='https://localhost.localstack.cloud:4566',
    region_name='us-east-1',
    aws_access_key_id='test',
    aws_secret_access_key='test',
    verify=False
)

def get_all_buckets():
    try:
        response = s3_client.list_buckets()
        return [bucket['Name'] for bucket in response['Buckets']]
    except Exception as e:
        print(f"Error listing buckets: {e}")
        return []

def delete_all_objects(bucket_name):
    try:
        # List all objects in the bucket
        response = s3_client.list_objects_v2(Bucket=bucket_name)

        if 'Contents' in response:
            objects_to_delete = [
                {'Key': obj['Key']} for obj in response['Contents']
            ]

            # Delete all objects
            if objects_to_delete:
                print(f"Deleting {len(objects_to_delete)} objects from bucket {bucket_name}")
                s3_client.delete_objects(
                    Bucket=bucket_name,
                    Delete={'Objects': objects_to_delete}
                )
                print(f"Successfully deleted all objects from bucket {bucket_name}")
            else:
                print(f"Bucket {bucket_name} is already empty")
        else:
            print(f"Bucket {bucket_name} is empty")
    except Exception as e:
        print(f"Error deleting objects from bucket {bucket_name}: {e}")

def ensure_example_file_exists():
    example_file_path = "../example.txt"

    # Check if example.txt exists, if not create it
    if not os.path.exists(example_file_path):
        print(f"Creating {example_file_path}")
        with open(example_file_path, 'w') as f:
            f.write("This is a test file for S3 upload and download verification.\n")
    else:
        print(f"{example_file_path} already exists")

    return example_file_path

def upload_file_to_bucket(bucket_name, file_path):
    try:
        file_name = os.path.basename(file_path)
        print(f"Uploading {file_path} to bucket {bucket_name} as {file_name}")
        s3_client.upload_file(file_path, bucket_name, file_name)
        print(f"Successfully uploaded {file_name} to bucket {bucket_name}")
    except Exception as e:
        print(f"Error uploading file to bucket {bucket_name}: {e}")

def main():
    print("Starting LocalStack S3 test")

    # Get all buckets
    buckets = get_all_buckets()
    print(f"Found buckets: {buckets}")

    if not buckets:
        print("No buckets found. Make sure you've applied the Terraform configuration.")
        return

    # For this example, we'll use the first bucket (should be bucket-1-local from our terragrunt config)
    target_bucket = buckets[0]

    # Delete all objects in the bucket
    delete_all_objects(target_bucket)

    # Ensure example.txt exists
    example_file = ensure_example_file_exists()

    # Upload example.txt to the bucket
    upload_file_to_bucket(target_bucket, example_file)

    print("LocalStack S3 test completed successfully!")

if __name__ == "__main__":
    main()
