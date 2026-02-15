################################################################################
# {
#   namespace_service_accounts       = ["default:my-app", "canary:my-app"]
#   cluster_ids   = ["*"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_cluster_autoscaler" {
  count = var.create_cluster_autoscaler && var.cluster_autoscaler.irsa_role_arn == null ? 1 : 0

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
        values   = [for sa in var.cluster_autoscaler.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "cluster_autoscaler" {
  count = var.create_cluster_autoscaler && var.cluster_autoscaler.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-autoscaler-role", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Cluster autoscaler role to allow examination and modification of EC2 Auto Scaling Groups"

  assume_role_policy    = data.aws_iam_policy_document.irsa_cluster_autoscaler[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.additional_tags

}

################################################################################
# Cluster Autoscaler Policy
################################################################################

# https://github.com/kubernetes/autoscaler/blob/master/cluster-autoscaler/cloudprovider/aws/README.md
data "aws_iam_policy_document" "cluster_autoscaler" {
  count = var.create_cluster_autoscaler && var.cluster_autoscaler.irsa_role_arn == null ? 1 : 0

  statement {
    actions = [
      "autoscaling:DescribeAutoScalingGroups",
      "autoscaling:DescribeAutoScalingInstances",
      "autoscaling:DescribeLaunchConfigurations",
      "autoscaling:DescribeTags",
      "ec2:DescribeLaunchTemplateVersions",
      "ec2:DescribeInstanceTypes",
    ]

    resources = ["*"]
  }

  dynamic "statement" {
    for_each = toset(var.cluster_autoscaler.cluster_ids)
    content {
      actions = [
        "autoscaling:SetDesiredCapacity",
        "autoscaling:TerminateInstanceInAutoScalingGroup",
        "autoscaling:UpdateAutoScalingGroup",
      ]

      resources = ["*"]

      condition {
        test     = "StringEquals"
        variable = "autoscaling:ResourceTag/kubernetes.io/cluster/${statement.value}"
        values   = ["owned"]
      }
    }
  }
}

resource "aws_iam_policy" "cluster_autoscaler" {
  count = var.create_cluster_autoscaler && var.cluster_autoscaler.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-autoscaler-policy", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Cluster autoscaler policy to allow examination and modification of EC2 Auto Scaling Groups"
  policy      = data.aws_iam_policy_document.cluster_autoscaler[0].json

  tags = var.additional_tags
}

resource "aws_iam_role_policy_attachment" "cluster_autoscaler" {
  count = var.create_cluster_autoscaler && var.cluster_autoscaler.irsa_role_arn == null ? 1 : 0

  role       = aws_iam_role.cluster_autoscaler[0].name
  policy_arn = aws_iam_policy.cluster_autoscaler[0].arn
}

################################################################################
# Bitbucket
################################################################################

resource "bitbucket_commit_file" "cluster_autoscaler" {
  count     = var.create_cluster_autoscaler && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace   = var.bitbucket_workspace
  filename    = "default-charts/cluster-autoscaler/values.yaml"
  branch      = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of aws-cluster-autoscaler"
  content = templatefile("${path.module}/templates/default-charts/cluster-autoscaler.yaml", {
    container_registry = coalesce(var.cluster_autoscaler.container_registry, var.container_registry_default, "null")
    cluster_id         = local.cluster_name
    region             = var.aws_region
    role               = try(aws_iam_role.cluster_autoscaler[0].arn, var.cluster_autoscaler.irsa_role_arn)
    tolerations        = replace(yamlencode(coalesce(var.tolerations_default, var.cluster_autoscaler.tolerations, [])), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
    node_selector      = replace(yamlencode(coalesce(var.node_selector_default, var.cluster_autoscaler.node_selector, "{}")), "\"", "")
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "cluster_autoscaler_chart" {
  count     = var.create_cluster_autoscaler && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace   = var.bitbucket_workspace
  filename    = "default-charts/cluster-autoscaler/Chart.yaml"
  branch      = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file chart of aws-cluster-autoscaler"
  content = templatefile("${path.module}/templates/default-charts/chart.yaml", {
    name          = "cluster-autoscaler"
    version       = var.cluster_autoscaler.version
    helm_registry = "https://kubernetes.github.io/autoscaler"
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "cluster_autoscaler_custom" {
  count     = var.create_cluster_autoscaler && local.create_custom_value ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace   = var.bitbucket_workspace
  filename    = "default-charts/cluster-autoscaler/${local.cluster_name}.yaml"
  branch      = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of aws-cluster-autoscaler for cluster ${local.cluster_name}"
  content = templatefile("${path.module}/templates/custom-values/cluster-autoscaler.yaml", {
    cluster_id = local.cluster_name
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}
