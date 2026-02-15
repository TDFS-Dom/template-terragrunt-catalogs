################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   hosted_zone_arns           = ["arn:aws:route53:::hostedzone/*"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_cert_manager" {
  count = var.create_cert_manager ? 1 : 0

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
        values   = [for sa in var.cert_manager.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "cert_manager" {
  count = var.create_cert_manager ? 1 : 0

  name        = substr(format("%s-cert-manager-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Cert Manager Role to allow management of Route53 hosted zone records"

  assume_role_policy    = data.aws_iam_policy_document.irsa_cert_manager[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# Cert Manager Policy
################################################################################

# https://cert-manager.io/docs/configuration/acme/dns01/route53/#set-up-an-iam-role
data "aws_iam_policy_document" "cert_manager" {
  count = var.create_cert_manager ? 1 : 0

  statement {
    actions   = ["route53:GetChange"]
    resources = ["arn:${local.partition}:route53:::change/*"]
  }

  statement {
    actions = [
      "route53:ChangeResourceRecordSets",
      "route53:ListResourceRecordSets"
    ]

    resources = var.cert_manager.hosted_zone_arns
  }

  statement {
    actions   = ["route53:ListHostedZonesByName"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "cert_manager" {
  count = var.create_cert_manager ? 1 : 0

  name        = substr(format("%s-cert-manager-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Cert Manager policy to allow management of Route53 hosted zone records"
  policy      = data.aws_iam_policy_document.cert_manager[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "cert_manager" {
  count = var.create_cert_manager ? 1 : 0

  role       = aws_iam_role.cert_manager[0].name
  policy_arn = aws_iam_policy.cert_manager[0].arn
}
