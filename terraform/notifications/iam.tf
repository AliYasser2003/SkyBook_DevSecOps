# Existing EKS OIDC Provider

data "aws_iam_openid_connect_provider" "eks" {
  arn = var.eks_oidc_provider_arn
}

# Restrict trust to the SkyBook backend ServiceAccount

data "aws_iam_policy_document" "backend_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.eks.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${data.aws_iam_openid_connect_provider.eks.url}:sub"

      values = [
        "system:serviceaccount:${var.k8s_namespace}:${var.backend_service_account}"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${data.aws_iam_openid_connect_provider.eks.url}:aud"

      values = ["sts.amazonaws.com"]
    }
  }
}

# Dedicated backend IAM role

resource "aws_iam_role" "backend_notifications" {
  name = "skybook-backend-notifications-role"

  assume_role_policy = data.aws_iam_policy_document.backend_assume_role.json

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Least-privilege SQS policy

data "aws_iam_policy_document" "backend_sqs_permissions" {
  statement {
    sid    = "AllowSendSkyBookNotifications"
    effect = "Allow"

    actions = [
      "sqs:SendMessage"
    ]

    resources = [
      aws_sqs_queue.notifications.arn
    ]
  }
}

resource "aws_iam_role_policy" "backend_sqs" {
  name = "skybook-backend-sqs-send-policy"
  role = aws_iam_role.backend_notifications.id

  policy = data.aws_iam_policy_document.backend_sqs_permissions.json
}
