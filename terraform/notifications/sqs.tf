# Dead Letter Queue

resource "aws_sqs_queue" "notification_dlq" {
  name                      = var.notification_dlq_name
  message_retention_seconds = 1209600

  sqs_managed_sse_enabled = true

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Notification DLQ"
  }
}

# Main Notification Queue

resource "aws_sqs_queue" "notifications" {
  name = var.notification_queue_name

  visibility_timeout_seconds = 180
  message_retention_seconds  = 345600

  receive_wait_time_seconds = 20

  sqs_managed_sse_enabled = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.notification_dlq.arn
    maxReceiveCount     = 5
  })

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Booking Email Notifications"
  }
}
