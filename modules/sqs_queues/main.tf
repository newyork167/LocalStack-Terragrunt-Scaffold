variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "is_localstack" {
  description = "Whether we're running in localstack"
  type        = bool
  default     = false
}

# SQS queues
resource "aws_sqs_queue" "queue1" {
  name = "queue-1-${var.environment}"
}

resource "aws_sqs_queue" "queue2" {
  name = "queue-2-${var.environment}"
}

resource "aws_sqs_queue" "queue3" {
  name = "queue-3-${var.environment}"
}

# SQS queue policies
resource "aws_sqs_queue_policy" "queue1_policy" {
  queue_url = aws_sqs_queue.queue1.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = aws_sqs_queue.queue1.arn
      }
    ]
  })
}

resource "aws_sqs_queue_policy" "queue2_policy" {
  queue_url = aws_sqs_queue.queue2.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = aws_sqs_queue.queue2.arn
      }
    ]
  })
}

resource "aws_sqs_queue_policy" "queue3_policy" {
  queue_url = aws_sqs_queue.queue3.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = aws_sqs_queue.queue3.arn
      }
    ]
  })
}

output "queue1_arn" {
  value = aws_sqs_queue.queue1.arn
}

output "queue2_arn" {
  value = aws_sqs_queue.queue2.arn
}

output "queue3_arn" {
  value = aws_sqs_queue.queue3.arn
}

output "queue1_url" {
  value = aws_sqs_queue.queue1.url
}

output "queue2_url" {
  value = aws_sqs_queue.queue2.url
}

output "queue3_url" {
  value = aws_sqs_queue.queue3.url
}
