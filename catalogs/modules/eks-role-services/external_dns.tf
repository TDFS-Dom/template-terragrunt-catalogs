################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   hosted_zone_arns           = ["arn:aws:route53:::hostedzone/*"]
#   assume_role_arns           = ["arn:aws:iam::111122223333:role/external-dns-cross-account"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_external_dns" {
  count = var.create_external_dns ? 1 : 0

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
        values   = [for sa in var.external_dns.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "external_dns" {
  count = var.create_external_dns ? 1 : 0

  name        = substr(format("%s-external-dns-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "External DNS role to allow management of Route53 hosted zone records"

  assume_role_policy    = data.aws_iam_policy_document.irsa_external_dns[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# External DNS Policy
################################################################################

# https://github.com/kubernetes-sigs/external-dns/blob/master/docs/tutorials/aws.md#iam-policy
data "aws_iam_policy_document" "external_dns" {
  count = var.create_external_dns ? 1 : 0

  statement {
    actions   = ["route53:ChangeResourceRecordSets"]
    resources = var.external_dns.hosted_zone_arns
  }

  statement {
    actions = [
      "route53:ListHostedZones",
      "route53:ListResourceRecordSets",
    ]

    resources = ["*"]
  }

  dynamic "statement" {
    for_each = length(var.external_dns.assume_role_arns) > 0 ? [1] : []
    content {
      effect    = "Allow"
      actions   = ["sts:AssumeRole"]
      resources = var.external_dns.assume_role_arns
    }
  }
}

resource "aws_iam_policy" "external_dns" {
  count = var.create_external_dns ? 1 : 0

  name        = substr(format("%s-external-dns-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "External DNS policy to allow management of Route53 hosted zone records"
  policy      = data.aws_iam_policy_document.external_dns[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "external_dns" {
  count = var.create_external_dns ? 1 : 0

  role       = aws_iam_role.external_dns[0].name
  policy_arn = aws_iam_policy.external_dns[0].arn
}
