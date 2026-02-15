################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   workspace_arns             = ["*"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_aws_prometheus" {
  count = var.create_aws_prometheus ? 1 : 0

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
        values   = [for sa in var.aws_prometheus.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "aws_prometheus" {
  count = var.create_aws_prometheus ? 1 : 0

  name        = substr(format("%s-aws-prometheus-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to for Amazon Managed Service for Prometheus"

  assume_role_policy    = data.aws_iam_policy_document.irsa_aws_prometheus[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# Amazon Managed Service for Prometheus Policy
################################################################################

# https://docs.aws.amazon.com/prometheus/latest/userguide/set-up-irsa.html
data "aws_iam_policy_document" "aws_prometheus" {
  count = var.create_aws_prometheus ? 1 : 0

  statement {
    actions = [
      "aps:RemoteWrite",
      "aps:QueryMetrics",
      "aps:GetSeries",
      "aps:GetLabels",
      "aps:GetMetricMetadata",
    ]

    resources = var.aws_prometheus.workspace_arns
  }
}

resource "aws_iam_policy" "aws_prometheus" {
  count = var.create_aws_prometheus ? 1 : 0

  name        = substr(format("%s-aws-prometheus-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to for Amazon Managed Service for Prometheus"
  policy      = data.aws_iam_policy_document.aws_prometheus[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "aws_prometheus" {
  count = var.create_aws_prometheus ? 1 : 0

  role       = aws_iam_role.aws_prometheus[0].name
  policy_arn = aws_iam_policy.aws_prometheus[0].arn
}
