################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   secrets_manager_arns       = ["arn:aws:secretsmanager:*:*:secret:*"]
#   ssm_parameter_arns         = ["arn:aws:ssm:*:*:parameter/*"]
#   custom_kms_arn             = ""
# }
################################################################################

data "aws_iam_policy_document" "irsa_external_secrets" {
  count = var.create_external_secrets ? 1 : 0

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
        values   = [for sa in var.external_secrets.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "external_secrets" {
  count = var.create_external_secrets ? 1 : 0

  name        = substr(format("%s-external-secrets-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to for External Secrets to retrieve secrets from AWS SSM and AWS Secrets Manager"

  assume_role_policy    = data.aws_iam_policy_document.irsa_external_secrets[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# External Secrets Policy
################################################################################

# https://github.com/external-secrets/kubernetes-external-secrets#add-a-secret
data "aws_iam_policy_document" "external_secrets" {
  count = var.create_external_secrets ? 1 : 0

  statement {
    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
    ]
    resources = var.external_secrets.ssm_parameter_arns
  }

  statement {
    actions   = ["secretsmanager:ListSecrets"]
    resources = ["*"]
  }

  statement {
    actions = [
      "secretsmanager:GetResourcePolicy",
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecretVersionIds",
    ]
    resources = var.external_secrets.secrets_manager_arns
  }
  statement {
    actions = [
      "ecr:DescribeRegistry",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:DescribeImages",
      "ecr:GetAuthorizationToken",
      "ecr:DescribeRepositories",
      "ecr:ListImages"
    ]
    resources = ["*"]
  }
  dynamic "statement" {
    for_each = var.external_secrets.custom_kms_arn != null || var.custom_kms_arn != null ? [1] : []
    content {
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
      ]
      resources = [coalesce(var.external_secrets.custom_kms_arn, var.custom_kms_arn)]
    }
  }
}

resource "aws_iam_policy" "external_secrets" {
  count = var.create_external_secrets ? 1 : 0

  name        = substr(format("%s-external-secrets-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to for External Secrets to retrieve secrets from AWS SSM and AWS Secrets Manager"
  policy      = data.aws_iam_policy_document.external_secrets[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "external_secrets" {
  count = var.create_external_secrets ? 1 : 0

  role       = aws_iam_role.external_secrets[0].name
  policy_arn = aws_iam_policy.external_secrets[0].arn
}
