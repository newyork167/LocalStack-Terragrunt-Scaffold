import boto3
import os

# === Config ===
localstack_endpoint = "http://localhost:4566"
aws_region = "us-east-1"
bucket_name = "bucket-1-local"
file_path = "example.txt"  # Local file to upload
key_name = os.path.basename(file_path)  # S3 object key
download_path = "downloaded_" + key_name  # Path to save downloaded file

# === Create S3 client with LocalStack endpoint ===
s3 = boto3.client(
    "s3",
    region_name=aws_region,
    endpoint_url=localstack_endpoint,
    aws_access_key_id="test",      # Dummy credentials for LocalStack
    aws_secret_access_key="test",
)

# === Ensure the bucket exists ===
def ensure_bucket(bucket):
    existing_buckets = [b["Name"] for b in s3.list_buckets()["Buckets"]]
    print("Existing buckets:", existing_buckets)
    if bucket not in existing_buckets:
        print(f"Creating bucket: {bucket}")
        s3.create_bucket(Bucket=bucket)
    else:
        print(f"Bucket already exists: {bucket}")

def create_test_file(file_path: str = "example.txt"):
    """Create a simple text file for testing."""
    # Check if file exists and remove it if it does
    if os.path.isfile(file_path):
        print(f"File already exists: {file_path}. Removing it.")
        os.remove(file_path)

    with open(file_path, "w") as f:
        f.write("This is a test file for S3 upload and download verification.\n")
    print(f"Test file created: {file_path}")

# === Upload file ===
def upload_file(bucket, file_path, key):
    print(f"Uploading {file_path} to s3://{bucket}/{key}")
    s3.upload_file(file_path, bucket, key)
    print("Upload complete.")

# === Download file ===
def download_file(bucket, key, download_path):
    print(f"Downloading s3://{bucket}/{key} to {download_path}")
    s3.download_file(bucket, key, download_path)
    print("Download complete.")

# === Compare original and downloaded files ===
def verify_files(original_path, downloaded_path):
    with open(original_path, "rb") as f1, open(downloaded_path, "rb") as f2:
        original = f1.read()
        downloaded = f2.read()
    if original == downloaded:
        print("✅ Verification passed: Files match.")
    else:
        print("❌ Verification failed: Files do NOT match.")

# === Run ===
if __name__ == "__main__":
    create_test_file(file_path)
    ensure_bucket(bucket_name)
    upload_file(bucket_name, file_path, key_name)
    download_file(bucket_name, key_name, download_path)
    verify_files(file_path, download_path)
