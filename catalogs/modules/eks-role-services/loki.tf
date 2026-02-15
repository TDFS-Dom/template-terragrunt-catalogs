################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   s3_bucket_arns             = ["*"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_loki" {
  count = var.create_loki ? 1 : 0

  dynamic "statement" {
    for_each = var.eks_provider_arn
    content {
      effect  = "Allow"
      actions = ["sts:AssumeRoleWithWebIdentity"]

      principals {
        type        = "Federated"
        identifiers = [statement.value]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:sub"
        values   = [for sa in var.loki.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "loki" {
  count = var.create_loki ? 1 : 0

  name        = substr(format("%s-loki-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides Loki permissions to store two different types of data: chunks and indexes"

  assume_role_policy    = data.aws_iam_policy_document.irsa_loki[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# Loki Policy
################################################################################

# https://grafana.com/docs/loki/latest/operations/storage/
data "aws_iam_policy_document" "loki" {
  count = var.create_loki ? 1 : 0

  statement {
    sid = "DynamoDBReadWrite"
    actions = [
      "dynamodb:BatchGetItem",
      "dynamodb:BatchWriteItem",
      "dynamodb:DeleteItem",
      "dynamodb:DescribeTable",
      "dynamodb:GetItem",
      "dynamodb:ListTagsOfResource",
      "dynamodb:PutItem",
      "dynamodb:Query",
      "dynamodb:TagResource",
      "dynamodb:UntagResource",
      "dynamodb:UpdateItem",
      "dynamodb:UpdateTable",
      "dynamodb:CreateTable",
      "dynamodb:DeleteTable",
    ]
    resources = ["arn:${local.partition}:dynamodb:*:*:table/*"]
  }

  statement {
    sid = "DynamoDBList"
    actions = [
      "dynamodb:ListTables",
    ]
    resources = ["*"]
  }

  statement {
    sid = "S3ReadWrite"
    actions = [
      "s3:GetObject",
      "s3:DeleteObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts",
    ]
    resources = distinct([for bucket in var.loki.s3_bucket_arns : bucket != "*" ? "${bucket}/*" : "*"])
  }

  statement {
    sid = "S3List"
    actions = [
      "s3:ListBucket",
    ]
    resources = var.loki.s3_bucket_arns
  }

  statement {
    sid = "DynamoDBAutoscaling"
    actions = [
      "application-autoscaling:DescribeScalableTargets",
      "application-autoscaling:DescribeScalingPolicies",
      "application-autoscaling:RegisterScalableTarget",
      "application-autoscaling:DeregisterScalableTarget",
      "application-autoscaling:PutScalingPolicy",
      "application-autoscaling:DeleteScalingPolicy",
    ]
    resources = ["*"]
  }

  statement {
    sid = "IamRole"
    actions = [
      "iam:GetRole",
      "iam:PassRole",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "loki" {
  count = var.create_loki ? 1 : 0

  name        = substr(format("%s-loki-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides Loki permissions to store two different types of data: chunks and indexes"
  policy      = data.aws_iam_policy_document.loki[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "loki" {
  count = var.create_loki ? 1 : 0

  role       = aws_iam_role.loki[0].name
  policy_arn = aws_iam_policy.loki[0].arn
}
