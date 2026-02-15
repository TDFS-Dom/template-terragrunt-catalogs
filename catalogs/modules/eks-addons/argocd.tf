################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_argocd" {
  count = var.create_argocd && var.argocd.irsa_role_arn == null ? 1 : 0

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
  count = var.create_argocd && var.argocd.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-argocd-role", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "IAM Role to be used by ArgoCD to gain AWS access"

  assume_role_policy    = data.aws_iam_policy_document.irsa_argocd[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.additional_tags

}

################################################################################
# Argocd Policy
################################################################################

data "aws_iam_policy_document" "argocd" {
  count = var.create_argocd && var.argocd.irsa_role_arn == null ? 1 : 0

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
  count = var.create_argocd && var.argocd.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-argocd-policy", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Policy to be used by ArgoCD to gain AWS access"
  policy      = data.aws_iam_policy_document.argocd[0].json

  tags = var.additional_tags
}

resource "aws_iam_role_policy_attachment" "argocd" {
  count = var.create_argocd && var.argocd.irsa_role_arn == null ? 1 : 0

  role       = aws_iam_role.argocd[0].name
  policy_arn = aws_iam_policy.argocd[0].arn
}

################################################################################
# Argocd Helm Chart
################################################################################

resource "random_string" "random" {
  count            = var.create_argocd ? 1 : 0
  length           = 16
  special          = true
  override_special = "/@£$"
}

resource "helm_release" "argocd" {
  count               = var.create_argocd ? 1 : 0
  name                = local.argocd_helm.name
  repository          = local.argocd_helm.repository
  repository_username = null
  repository_password = null
  chart               = local.argocd_helm.chart
  version             = local.argocd_helm.version
  namespace           = local.namespace_default.argocd
  timeout             = 600
  cleanup_on_fail     = true
  reuse_values        = true
  reset_values        = true

  values = [
    templatefile("${path.module}/templates/default-charts/argocd.yaml", {
      username           = "null"
      password           = "null"
      container_registry = coalesce(var.container_registry_default, "null")
      role               = try(aws_iam_role.argocd[0].arn, var.argocd.irsa_role_arn)
      hook_token         = lookup(local.bitbucket_repository_secret, "token", random_string.random[0].result)
      tolerations        = replace(yamlencode(coalesce(var.tolerations_default, [])), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
      node_selector      = replace(yamlencode(coalesce(var.node_selector_default, "{}")), "\"", "")
    })
  ]

  set = [
    for k, v in local.argocd_values : {
      name  = k
      value = v
    }
  ]
  depends_on = [
    kubernetes_namespace.namespaces,
  ]
}
resource "kubernetes_secret" "argocd_git_creds" {
  count = var.create_argocd ? 1 : 0

  metadata {
    name      = "ssh-bitbucket-repo"
    namespace = local.namespace_default.argocd
    labels = {
      "argocd.argoproj.io/secret-type" = "repository"
    }
  }

  data = {
    type          = "git"
    name          = "ssh-bitbucket-repo"
    url           = lookup(local.bitbucket_repository_secret, "repo_ssh", format("git@bitbucket.org:%s/%s.git", "swohn", lower(var.bitbucket_repo.name)))
    sshPrivateKey = tls_private_key.repo_key.private_key_openssh
  }

  type = "Opaque"
}


# resource "kubernetes_secret" "argocd_helm_creds" {
#   count = var.create_argocd ? 1 : 0
#   metadata {
#     name      = "helm-creds"
#     namespace = try(local.namespace_default.argocd, "argo-cd")
#     labels = {
#       "argocd.argoproj.io/secret-type" = "repository",
#       "argocd.argoproj.io/instance"    = "argocd-credentials"
#     }
#     annotations = {
#       "argocd.argoproj.io/sync-options" = "Prune=false"
#     }
#   }
#   data = {
#     username = lookup(local.helm_registry_secret, "username", null)
#     password = lookup(local.helm_registry_secret, "password", null)
#     url      = lookup(local.helm_registry_secret, "repository", null)
#     type     = "helm"
#     name     = "helm-creds"
#   }
#   type = "Opaque"
# }

resource "kubernetes_secret" "argocd_cluster_creds" {
  count = var.create_argocd ? 1 : 0
  metadata {
    name      = local.cluster_name
    namespace = try(local.namespace_default.argocd, "argo-cd")
    labels = {
      "argocd.argoproj.io/secret-type" = "cluster",
      "deployed-by"                    = "DevOps"
    }
    annotations = {
      "cluster-id"       = local.cluster_name
      "account-id"       = local.account_id
      "cluster-endpoint" = coalesce(var.eks_cluster_endpoint, "required-cluster-endpoint")
      "vpc-id"           = coalesce(var.vpc_id, "required-vpc-id")
    }
  }
  data = {
    config = "{\"tlsClientConfig\":{\"insecure\":false}}"
    name   = local.cluster_name
    server = "https://kubernetes.default.svc"

  }
  type = "Opaque"
}

resource "bitbucket_hook" "argocd" {
  count = var.create_argocd && var.create_bitbucket_repo ? 1 : 0

  repository = lower(var.bitbucket_repo.name)
  owner      = var.bitbucket_workspace
  description = "Argo CD webhook"
  url         = format("%s/api/webhook", var.argocd.url)
  secret      = random_string.secret_key[0].result
  active      = true
  events      = ["repo:push"]
}

resource "random_string" "secret_key" {
  count = var.create_argocd && var.create_bitbucket_repo ? 1 : 0
  length  = 16
  special = true
}