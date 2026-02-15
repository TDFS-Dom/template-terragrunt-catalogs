################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_argocd" {
  count = var.create_argocd ? 1 : 0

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
        values   = [for sa in var.argocd.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "argocd" {
  count = var.create_argocd ? 1 : 0

  name        = substr(format("%s-argocd-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "IAM Role to be used by ArgoCD to gain AWS access"

  assume_role_policy    = data.aws_iam_policy_document.irsa_argocd[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# Argocd Policy
################################################################################

data "aws_iam_policy_document" "argocd" {
  count = var.create_argocd ? 1 : 0

  statement {
    sid    = "AssumeRole"
    effect = "Allow"
    actions = [
      "sts:AssumeRole",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "argocd" {
  count = var.create_argocd ? 1 : 0

  name        = substr(format("%s-argocd-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Policy to be used by ArgoCD to gain AWS access"
  policy      = data.aws_iam_policy_document.argocd[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "argocd" {
  count = var.create_argocd ? 1 : 0

  role       = aws_iam_role.argocd[0].name
  policy_arn = aws_iam_policy.argocd[0].arn
}
