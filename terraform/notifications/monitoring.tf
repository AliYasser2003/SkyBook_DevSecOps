# Import the Lambda log group already created by AWS.
import {
  to = aws_cloudwatch_log_group.notification_worker
  id = "/aws/lambda/skybook-notification-worker"
}

resource "aws_cloudwatch_log_group" "notification_worker" {
  name              = "/aws/lambda/skybook-notification-worker"
  retention_in_days = 30

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Count application-level notification processing failures.
# The worker logs this exact phrase when an SQS record fails.
resource "aws_cloudwatch_log_metric_filter" "notification_failures" {
  name           = "SkyBook-Notification-Processing-Failures"
  log_group_name = aws_cloudwatch_log_group.notification_worker.name
  pattern        = "\"Failed to process SQS message\""

  metric_transformation {
    name      = "ProcessingFailures"
    namespace = "SkyBook/Notifications"
    value     = "1"
  }
}

# Lambda execution errors.
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "SkyBook-Notification-Lambda-Errors"
  alarm_description   = "Lambda invocation errors detected."
  namespace           = "AWS/Lambda"
  metric_name         = "Errors"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.notification_worker.function_name
  }
}

# Lambda throttling.
resource "aws_cloudwatch_metric_alarm" "lambda_throttles" {
  alarm_name          = "SkyBook-Notification-Lambda-Throttles"
  alarm_description   = "Notification Lambda invocations are being throttled."
  namespace           = "AWS/Lambda"
  metric_name         = "Throttles"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.notification_worker.function_name
  }
}

# Alert when execution approaches the 30-second Lambda timeout.
resource "aws_cloudwatch_metric_alarm" "lambda_duration" {
  alarm_name          = "SkyBook-Notification-Lambda-High-Duration"
  alarm_description   = "Notification Lambda execution reached 24 seconds."
  namespace           = "AWS/Lambda"
  metric_name         = "Duration"
  statistic           = "Maximum"
  unit                = "Milliseconds"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 24000
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.notification_worker.function_name
  }
}

# Alert when the main SQS queue accumulates messages.
resource "aws_cloudwatch_metric_alarm" "sqs_backlog" {
  alarm_name          = "SkyBook-Notification-SQS-Backlog"
  alarm_description   = "More than 10 notification messages are waiting."
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 10
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = aws_sqs_queue.notifications.name
  }
}

# Alert when the oldest queued message is older than five minutes.
resource "aws_cloudwatch_metric_alarm" "sqs_oldest_message" {
  alarm_name          = "SkyBook-Notification-SQS-Oldest-Message"
  alarm_description   = "A notification has waited more than five minutes."
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateAgeOfOldestMessage"
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 300
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = aws_sqs_queue.notifications.name
  }
}

# Any message reaching the DLQ requires investigation.
resource "aws_cloudwatch_metric_alarm" "dlq_not_empty" {
  alarm_name          = "SkyBook-Notification-DLQ-Not-Empty"
  alarm_description   = "At least one notification reached the dead-letter queue."
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = aws_sqs_queue.notification_dlq.name
  }
}

# Detect application-level SQS processing failures.
resource "aws_cloudwatch_metric_alarm" "notification_failures" {
  alarm_name          = "SkyBook-Notification-Processing-Failures"
  alarm_description   = "The notification worker logged a processing failure."
  namespace           = "SkyBook/Notifications"
  metric_name         = "ProcessingFailures"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
}
