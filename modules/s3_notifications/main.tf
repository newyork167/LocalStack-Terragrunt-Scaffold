variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "bucket1_id" {
  description = "ID of bucket 1"
  type        = string
}

variable "queue1_arn" {
  description = "ARN of queue 1"
  type        = string
}

# S3 bucket notification
resource "aws_s3_bucket_notification" "s3_to_sqs" {
  bucket = var.bucket1_id

  queue {
    queue_arn = var.queue1_arn
    events    = ["s3:ObjectCreated:*"]
  }
}
