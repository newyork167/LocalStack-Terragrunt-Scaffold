variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "is_localstack" {
  description = "Whether we're running in localstack"
  type        = bool
  default     = false
}

# S3 buckets
resource "aws_s3_bucket" "bucket1" {
  bucket = "bucket-1-${var.environment}"
}

resource "aws_s3_bucket" "bucket2" {
  bucket = "bucket-2-${var.environment}"
}

output "bucket1_name" {
  value = aws_s3_bucket.bucket1.bucket
}

output "bucket2_name" {
  value = aws_s3_bucket.bucket2.bucket
}

output "bucket1_arn" {
  value = aws_s3_bucket.bucket1.arn
}

output "bucket2_arn" {
  value = aws_s3_bucket.bucket2.arn
}
