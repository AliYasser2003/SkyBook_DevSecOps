output "notification_queue_name" {
  value = aws_sqs_queue.notifications.name
}

output "notification_queue_url" {
  value = aws_sqs_queue.notifications.url
}

output "notification_queue_arn" {
  value = aws_sqs_queue.notifications.arn
}

output "notification_dlq_arn" {
  value = aws_sqs_queue.notification_dlq.arn
}

output "backend_iam_role_arn" {
  value = aws_iam_role.backend_notifications.arn
}

output "eks_oidc_provider_arn" {
  value = data.aws_iam_openid_connect_provider.eks.arn
}

output "notification_table_name" {
  value = aws_dynamodb_table.notification_idempotency.name
}

output "notification_table_arn" {
  value = aws_dynamodb_table.notification_idempotency.arn
}

output "notification_lambda_role_arn" {
  value = aws_iam_role.notification_lambda.arn
}

output "notification_lambda_function_name" {
  value = aws_lambda_function.notification_worker.function_name
}

output "notification_lambda_function_arn" {
  value = aws_lambda_function.notification_worker.arn
}

output "notification_event_source_mapping_uuid" {
  value = aws_lambda_event_source_mapping.notification_queue.uuid
}
