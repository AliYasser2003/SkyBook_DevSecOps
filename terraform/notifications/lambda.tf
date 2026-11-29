# SkyBook notification worker
resource "aws_lambda_function" "notification_worker" {
  function_name = "skybook-notification-worker"
  description   = "Processes SkyBook booking notifications through SQS and SES."

  role    = aws_iam_role.notification_lambda.arn
  runtime = "python3.12"
  handler = "notification_worker.lambda_handler"

  filename         = "${path.module}/notification_worker.zip"
  source_code_hash = filebase64sha256("${path.module}/notification_worker.zip")

  timeout     = 30
  memory_size = 256

  environment {
    variables = {
      DYNAMODB_TABLE = aws_dynamodb_table.notification_idempotency.name
      SES_FROM_EMAIL = var.ses_sender_email
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy.lambda_notifications
  ]

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Booking Email Notifications"
  }
}

# SQS trigger - intentionally disabled until initial deployment is verified.
resource "aws_lambda_event_source_mapping" "notification_queue" {
  event_source_arn = aws_sqs_queue.notifications.arn
  function_name    = aws_lambda_function.notification_worker.arn

  enabled = true

  batch_size                         = 5
  maximum_batching_window_in_seconds = 0

  function_response_types = [
    "ReportBatchItemFailures"
  ]
}
