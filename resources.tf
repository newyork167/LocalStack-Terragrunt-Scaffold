resource "aws_s3_bucket" "bucket1" {
  bucket = "Can"
}

resource "aws_s3_bucket" "bucket2" {
  bucket = "bucket-2"
}

resource "aws_sqs_queue" "queue1" {
  name = "queue-1"
}

resource "aws_sqs_queue" "queue2" {
  name = "queue-2"
}

resource "aws_sqs_queue" "queue3" {
  name = "queue-3"
}

resource "aws_iam_role" "lambda_exec" {
  name = "lambda_exec_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

data "archive_file" "lambda1" {
  type        = "zip"
  source_dir  = "${path.module}/lambdas/lambda1"
  output_path = "${path.module}/lambdas/lambda1/lambda1.zip"
}

data "archive_file" "lambda2" {
  type        = "zip"
  source_dir  = "${path.module}/lambdas/lambda2"
  output_path = "${path.module}/lambdas/lambda2/lambda2.zip"
}

data "archive_file" "lambda3" {
  type        = "zip"
  source_dir  = "${path.module}/lambdas/lambda3"
  output_path = "${path.module}/lambdas/lambda3/lambda3.zip"
}

resource "aws_lambda_function" "lambda1" {
  function_name = "lambda1"
  role          = aws_iam_role_policy.lambda_exec.arn
  handler       = "lambda1.handler"
  runtime       = "nodejs18.x"
  filename      = data.archive_file.lambda1.output_path
  source_code_hash = data.archive_file.lambda1.output_base64sha256

  environment {
    variables = {
      IS_LOCALSTACK = "true"  # Set to "false" for production
      QUEUE2_NAME   = aws_sqs_queue.queue2.name
      QUEUE2_URL    = aws_sqs_queue.queue2.url
      AWS_ACCOUNT_ID = "000000000000"  # LocalStack default, change for production
    }
  }
}

resource "aws_lambda_function" "lambda2" {
  function_name = "lambda2"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "lambda2.handler"
  runtime       = "nodejs18.x"
  filename      = data.archive_file.lambda2.output_path
  source_code_hash = data.archive_file.lambda2.output_base64sha256
}

resource "aws_lambda_function" "lambda3" {
  function_name = "lambda3"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "lambda3.handler"
  runtime       = "nodejs18.x"
  filename      = data.archive_file.lambda3.output_path
  source_code_hash = data.archive_file.lambda3.output_base64sha256
}

resource "aws_lambda_event_source_mapping" "event1" {
  event_source_arn = aws_sqs_queue.queue1.arn
  function_name    = aws_lambda_function.lambda1.arn
}

resource "aws_lambda_event_source_mapping" "event2" {
  event_source_arn = aws_sqs_queue.queue2.arn
  function_name    = aws_lambda_function.lambda2.arn
}

resource "aws_lambda_event_source_mapping" "event3" {
  event_source_arn = aws_sqs_queue.queue3.arn
  function_name    = aws_lambda_function.lambda3.arn
}

resource "aws_s3_bucket_notification" "s3_to_sqs" {
  bucket = aws_s3_bucket.bucket1.id

  queue {
    queue_arn     = aws_sqs_queue.queue1.arn
    events        = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_sqs_queue.queue1]
}

data "aws_caller_identity" "current" {}

# IAM policy for Lambda to interact with SQS
resource "aws_iam_policy" "lambda_sqs_policy" {
  name = "lambda_sqs_policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:SendMessage"
        ]
        Resource = [
          aws_sqs_queue.queue1.arn,
          aws_sqs_queue.queue2.arn,
          aws_sqs_queue.queue3.arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Attach the policy to the Lambda execution role
resource "aws_iam_role_policy_attachment" "lambda_sqs_policy_attachment" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = aws_iam_policy.lambda_sqs_policy.arn
}

# SQS queue policy to allow Lambda to receive messages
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
