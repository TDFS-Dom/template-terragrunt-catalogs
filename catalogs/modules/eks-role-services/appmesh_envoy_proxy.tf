################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_appmesh_envoy_proxy" {
  count = var.create_appmesh_envoy_proxy ? 1 : 0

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
        values   = [for sa in var.appmesh_envoy_proxy.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "appmesh_envoy_proxy" {
  count = var.create_appmesh_envoy_proxy ? 1 : 0

  name        = substr(format("%s-appmesh-envoy-proxy-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to for appmesh envoy proxy"

  assume_role_policy    = data.aws_iam_policy_document.irsa_appmesh_envoy_proxy[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# Appmesh envoy proxy
################################################################################
# https://github.com/aws/aws-app-mesh-controller-for-k8s/blob/f4a551399c4a4428d31692d0e6d944c2b78f2753/config/helm/appmesh-controller/README.md#with-irsa
# https://raw.githubusercontent.com/aws/aws-app-mesh-controller-for-k8s/master/config/iam/envoy-iam-policy.json
data "aws_iam_policy_document" "appmesh_envoy_proxy" {
  count = var.create_appmesh_envoy_proxy ? 1 : 0

  statement {
    actions = [
      "appmesh:StreamAggregatedResources"
    ]
    resources = ["*"]
  }

  statement {
    actions = [
      "acm:ExportCertificate",
      "acm-pca:GetCertificateAuthorityCertificate"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "appmesh_envoy_proxy" {
  count = var.create_appmesh_envoy_proxy ? 1 : 0

  name        = substr(format("%s-appmesh-envoy-proxy-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to for appmesh envoy proxy"
  policy      = data.aws_iam_policy_document.appmesh_envoy_proxy[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "appmesh_envoy_proxy" {
  count = var.create_appmesh_envoy_proxy ? 1 : 0

  role       = aws_iam_role.appmesh_envoy_proxy[0].name
  policy_arn = aws_iam_policy.appmesh_envoy_proxy[0].arn
}
