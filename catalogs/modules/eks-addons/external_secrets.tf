################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   secrets_manager_arns       = ["arn:aws:secretsmanager:*:*:secret:*"]
#   ssm_parameter_arns         = ["arn:aws:ssm:*:*:parameter/*"]
#   custom_kms_arn             = ""
# }
################################################################################

data "aws_iam_policy_document" "irsa_external_secrets" {
  count = var.create_external_secrets && var.external_secrets.irsa_role_arn == null ? 1 : 0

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
  count = var.create_external_secrets && var.external_secrets.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-external-secrets-role", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to for External Secrets to retrieve secrets from AWS SSM and AWS Secrets Manager"

  assume_role_policy    = data.aws_iam_policy_document.irsa_external_secrets[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.additional_tags

}

################################################################################
# External Secrets Policy
################################################################################

# https://github.com/external-secrets/kubernetes-external-secrets#add-a-secret
data "aws_iam_policy_document" "external_secrets" {
  count = var.create_external_secrets && var.external_secrets.irsa_role_arn == null ? 1 : 0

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
  count = var.create_external_secrets && var.external_secrets.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-external-secrets-policy", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to for External Secrets to retrieve secrets from AWS SSM and AWS Secrets Manager"
  policy      = data.aws_iam_policy_document.external_secrets[0].json

  tags = var.additional_tags
}

resource "aws_iam_role_policy_attachment" "external_secrets" {
  count = var.create_external_secrets && var.external_secrets.irsa_role_arn == null ? 1 : 0

  role       = aws_iam_role.external_secrets[0].name
  policy_arn = aws_iam_policy.external_secrets[0].arn
}

################################################################################
# Bitbucket
################################################################################

resource "bitbucket_commit_file" "external_secrets" {
  count     = var.create_external_secrets && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  filename    = "default-charts/external-secrets/values.yaml"
  workspace   = var.bitbucket_workspace
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of external-secrets"
  content = templatefile("${path.module}/templates/default-charts/external-secrets.yaml", {
    container_registry = coalesce(var.external_secrets.container_registry, var.container_registry_default, "null")
    role               = try(aws_iam_role.external_secrets[0].arn, var.external_secrets.irsa_role_arn)
    tolerations        = replace(yamlencode(coalesce(var.tolerations_default, var.external_secrets.tolerations, [])), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
    node_selector      = replace(yamlencode(coalesce(var.node_selector_default, var.external_secrets.node_selector, "{}")), "\"", "")
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "external_secrets_chart" {
  count     = var.create_external_secrets && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace   = var.bitbucket_workspace
  filename    = "default-charts/external-secrets/Chart.yaml"
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file chart of external-secrets"
  content = templatefile("${path.module}/templates/default-charts/chart.yaml", {
    name          = "external-secrets"
    version       = var.external_secrets.version
    helm_registry = "https://charts.external-secrets.io"
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "external_secrets_custom" {
  count     = var.create_external_secrets && local.create_custom_value ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  filename    = "default-charts/external-secrets/${local.cluster_name}.yaml"
  workspace   = var.bitbucket_workspace
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of external-secrets for cluster ${local.cluster_name}"
  content = templatefile("${path.module}/templates/custom-values/default.yaml", {
    cluster_id = local.cluster_name
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}
