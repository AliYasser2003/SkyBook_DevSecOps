data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

# Allow AWS Lambda to assume this role.
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "notification_lambda" {
  name               = var.lambda_role_name
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Notification Lambda Execution"
  }
}

# Basic CloudWatch Logs permissions.
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.notification_lambda.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

locals {
  ses_identity_arn = "arn:${data.aws_partition.current.partition}:ses:${var.aws_region}:${data.aws_caller_identity.current.account_id}:identity/${var.ses_sender_email}"
}

# Least-privilege permissions for SQS, DynamoDB and SES.
data "aws_iam_policy_document" "lambda_notifications" {
  statement {
    sid    = "ConsumeSkyBookNotifications"
    effect = "Allow"

    actions = [
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:ChangeMessageVisibility"
    ]

    resources = [
      aws_sqs_queue.notifications.arn
    ]
  }

  statement {
    sid    = "ManageNotificationIdempotency"
    effect = "Allow"

    actions = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:UpdateItem"
    ]

    resources = [
      aws_dynamodb_table.notification_idempotency.arn
    ]
  }

  statement {
    sid    = "SendSkyBookEmails"
    effect = "Allow"

    actions = [
      "ses:SendEmail"
    ]

    resources = [
      local.ses_identity_arn
    ]

    condition {
      test     = "StringEquals"
      variable = "ses:FromAddress"

      values = [
        var.ses_sender_email
      ]
    }
  }
}

resource "aws_iam_role_policy" "lambda_notifications" {
  name   = "skybook-lambda-notifications-policy"
  role   = aws_iam_role.notification_lambda.id
  policy = data.aws_iam_policy_document.lambda_notifications.json
}
