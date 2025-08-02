variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "is_localstack" {
  description = "Whether we're running in localstack"
  type        = bool
  default     = false
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
}

variable "queue1_arn" {
  description = "ARN of queue 1"
  type        = string
}

variable "queue2_arn" {
  description = "ARN of queue 2"
  type        = string
}

variable "queue3_arn" {
  description = "ARN of queue 3"
  type        = string
}

variable "queue2_url" {
  description = "URL of queue 2"
  type        = string
}

# IAM role for Lambda
resource "aws_iam_role" "lambda_exec" {
  name = "lambda_exec_role_${var.environment}"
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

# IAM policy for Lambda to interact with SQS
resource "aws_iam_policy" "lambda_sqs_policy" {
  name = "lambda_sqs_policy_${var.environment}"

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
          var.queue1_arn,
          var.queue2_arn,
          var.queue3_arn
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

# output "lambda_path" {
#   value = "${path_relative_to_include()}"
# }

# Lambda function archives
data "archive_file" "lambda1" {
  type        = "zip"
  source_dir  = "${path.module}/../../../../../../../lambdas/lambda1"
  output_path = "${path.module}/lambdas/lambda1.zip"
}

data "archive_file" "lambda2" {
  type        = "zip"
  source_dir  = "${path.module}/../../../../../../../lambdas/lambda2"
  output_path = "${path.module}/lambdas/lambda2.zip"
}

data "archive_file" "lambda3" {
  type        = "zip"
  source_dir  = "${path.module}/../../../../../../../lambdas/lambda3"
  output_path = "${path.module}/lambda3.zip"
}

# Lambda functions
resource "aws_lambda_function" "lambda1" {
  function_name = "lambda1-${var.environment}"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "lambda1.handler"
  runtime       = "nodejs18.x"
  filename      = data.archive_file.lambda1.output_path
  source_code_hash = data.archive_file.lambda1.output_base64sha256

  environment {
    variables = {
      IS_LOCALSTACK = var.is_localstack ? "true" : "false"
      QUEUE2_NAME   = "queue-2-${var.environment}"
      QUEUE2_URL    = var.queue2_url
      AWS_ACCOUNT_ID = var.aws_account_id
      ENVIRONMENT   = var.environment
    }
  }
}

resource "aws_lambda_function" "lambda2" {
  function_name = "lambda2-${var.environment}"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "lambda2.handler"
  runtime       = "nodejs18.x"
  filename      = data.archive_file.lambda2.output_path
  source_code_hash = data.archive_file.lambda2.output_base64sha256

  environment {
    variables = {
      ENVIRONMENT = var.environment
    }
  }
}

resource "aws_lambda_function" "lambda3" {
  function_name = "lambda3-${var.environment}"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "lambda3.handler"
  runtime       = "nodejs18.x"
  filename      = data.archive_file.lambda3.output_path
  source_code_hash = data.archive_file.lambda3.output_base64sha256

  environment {
    variables = {
      ENVIRONMENT = var.environment
    }
  }
}

# Event source mappings
resource "aws_lambda_event_source_mapping" "event1" {
  event_source_arn = var.queue1_arn
  function_name    = aws_lambda_function.lambda1.arn
}

resource "aws_lambda_event_source_mapping" "event2" {
  event_source_arn = var.queue2_arn
  function_name    = aws_lambda_function.lambda2.arn
}

resource "aws_lambda_event_source_mapping" "event3" {
  event_source_arn = var.queue3_arn
  function_name    = aws_lambda_function.lambda3.arn
}

output "lambda1_arn" {
  value = aws_lambda_function.lambda1.arn
}

output "lambda2_arn" {
  value = aws_lambda_function.lambda2.arn
}

output "lambda3_arn" {
  value = aws_lambda_function.lambda3.arn
}
