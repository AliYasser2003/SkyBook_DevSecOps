variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "skybook"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "Learning"
}

variable "eks_oidc_provider_arn" {
  description = "Existing EKS OIDC provider ARN"
  type        = string

  default = "arn:aws:iam::107759015479:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/6AE52BD1CE94FCEABCF1AB44C67AA9E8"
}

variable "k8s_namespace" {
  description = "Backend Kubernetes namespace"
  type        = string
  default     = "skybook"
}

variable "backend_service_account" {
  description = "Backend Kubernetes ServiceAccount"
  type        = string
  default     = "skybook-backend"
}

variable "notification_queue_name" {
  description = "SQS notification queue name"
  type        = string
  default     = "skybook-notifications"
}

variable "notification_dlq_name" {
  description = "SQS dead-letter queue name"
  type        = string
  default     = "skybook-notifications-dlq"
}


variable "notification_table_name" {
  description = "DynamoDB notification idempotency table"
  type        = string
  default     = "skybook-notification-idempotency"
}

variable "lambda_role_name" {
  description = "Lambda notification execution role"
  type        = string
  default     = "skybook-notification-lambda-role"
}

variable "ses_sender_email" {
  description = "Verified SES sender email identity"
  type        = string
  default     = "aliyasserali0111@gmail.com"
}
