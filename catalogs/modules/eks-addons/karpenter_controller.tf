################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   ssm_parameter_arns         = ["arn:aws:ssm:*:*:parameter/aws/service/*"]
#   cluster_id                 = []
#   sqs_queue_arn              = null
#   tag_key                    = "karpenter.sh/discovery"
# }
################################################################################

data "aws_iam_policy_document" "irsa_karpenter_controller" {
  count = var.create_karpenter_controller && var.karpenter_controller.irsa_role_arn == null ? 1 : 0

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
        values   = [for sa in var.karpenter_controller.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "karpenter_controller" {
  count = var.create_karpenter_controller && var.karpenter_controller.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-karpenter-controller-role", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to automatically provisions new nodes via the Karpenter"

  assume_role_policy    = data.aws_iam_policy_document.irsa_karpenter_controller[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.additional_tags

}

################################################################################
# Karpenter Controller Policy
################################################################################

# curl -fsSL https://karpenter.sh/v0.6.1/getting-started/cloudformation.yaml
data "aws_iam_policy_document" "karpenter_controller" {
  count = var.create_karpenter_controller && var.karpenter_controller.irsa_role_arn == null ? 1 : 0

  statement {
    actions = [
      "ec2:CreateLaunchTemplate",
      "ec2:CreateFleet",
      "ec2:CreateTags",
      "ec2:DescribeLaunchTemplates",
      "ec2:DescribeImages",
      "ec2:DescribeInstances",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeSubnets",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeInstanceTypeOfferings",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeSpotPriceHistory",
      "pricing:GetProducts",
      "ec2:DescribeTags",
      "ec2:RunInstances",
      "ec2:TerminateInstances",
      "ec2:DeleteLaunchTemplate",
      "eks:DescribeCluster",
    ]

    resources = ["*"]
  }

  statement {
    actions = [
      "ec2:TerminateInstances",
      "ec2:DeleteLaunchTemplate",
    ]

    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "ec2:ResourceTag/${var.karpenter_controller.tag_key}"
      values   = local.karpenter_cluster_ids
    }
  }

  statement {
    actions = ["ec2:RunInstances"]
    resources = [
      "arn:${local.partition}:ec2:*:${local.account_id}:launch-template/*",
    ]

    condition {
      test     = "StringEquals"
      variable = "ec2:ResourceTag/${var.karpenter_controller.tag_key}"
      values   = local.karpenter_cluster_ids
    }
  }

  statement {
    actions = ["ec2:RunInstances"]
    resources = [
      "arn:${local.partition}:ec2:*::image/*",
      "arn:${local.partition}:ec2:*::snapshot/*",
      "arn:${local.partition}:ec2:*:${local.account_id}:instance/*",
      "arn:${local.partition}:ec2:*:${local.account_id}:spot-instances-request/*",
      "arn:${local.partition}:ec2:*:${local.account_id}:security-group/*",
      "arn:${local.partition}:ec2:*:${local.account_id}:volume/*",
      "arn:${local.partition}:ec2:*:${local.account_id}:network-interface/*",
      "arn:${local.partition}:ec2:*:${local.account_id}:subnet/*",
    ]
  }

  statement {
    actions   = ["ssm:GetParameter"]
    resources = var.karpenter_controller.ssm_parameter_arns
  }

  statement {
    actions   = ["eks:DescribeCluster"]
    resources = [for id in local.karpenter_cluster_ids : "arn:${local.partition}:eks:*:${local.account_id}:cluster/${id}"]
  }

  statement {
    actions   = ["iam:PassRole"]
    resources = ["arn:${local.partition}:iam::${local.account_id}:role/*"]
  }

  dynamic "statement" {
    for_each = var.karpenter_controller.enable_spot_termination ? [1] : []

    content {
      actions = [
        "sqs:DeleteMessage",
        "sqs:GetQueueUrl",
        "sqs:GetQueueAttributes",
        "sqs:ReceiveMessage",
      ]
      resources = ["arn:${local.partition}:sqs:*:${local.account_id}:*"]
    }
  }

  dynamic "statement" {
    for_each = var.karpenter_controller.node_iam_instance_profile ? [1] : []

    content {
      actions = [
        "iam:AddRoleToInstanceProfile",
        "iam:CreateInstanceProfile",
        "iam:DeleteInstanceProfile",
        "iam:GetInstanceProfile",
        "iam:RemoveRoleFromInstanceProfile",
        "iam:TagInstanceProfile",
      ]
      resources = ["*"]
    }
  }
}

resource "aws_iam_policy" "karpenter_controller" {
  count = var.create_karpenter_controller && var.karpenter_controller.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-karpenter-controller-policy", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to automatically provisions new nodes via the Karpenter"
  policy      = data.aws_iam_policy_document.karpenter_controller[0].json

  tags = var.additional_tags
}

resource "aws_iam_role_policy_attachment" "karpenter_controller" {
  count = var.create_karpenter_controller && var.karpenter_controller.irsa_role_arn == null ? 1 : 0

  role       = aws_iam_role.karpenter_controller[0].name
  policy_arn = aws_iam_policy.karpenter_controller[0].arn
}

################################################################################
# Karpenter Controller SQS
################################################################################

data "aws_iam_policy_document" "karpenter_controller_queue_event" {
  count = local.enable_spot_termination ? 1 : 0
  statement {
    effect = "Allow"
    principals {
      type = "Service"
      identifiers = [
        "events.amazonaws.com",
        "sqs.amazonaws.com",
      ]
    }
    actions = [
      "sqs:SendMessage",
    ]
    resources = [
      aws_sqs_queue.karpenter_controller_queue[0].arn
    ]
  }
}

resource "aws_sqs_queue" "karpenter_controller_queue" {
  count = local.enable_spot_termination ? 1 : 0
  name  = "${local.cluster_name}-karpenter"

  kms_master_key_id = coalesce(var.karpenter_controller.custom_kms_arn, var.custom_kms_arn)

  tags = var.additional_tags
}

resource "aws_sqs_queue_policy" "karpenter_controller_queue_policy" {
  count     = local.enable_spot_termination ? 1 : 0
  queue_url = aws_sqs_queue.karpenter_controller_queue[0].id
  policy    = data.aws_iam_policy_document.karpenter_controller_queue_event[0].json
}

################################################################################
# Node Termination Event Rules
################################################################################

locals {
  enable_spot_termination = var.create_karpenter_controller && var.karpenter_controller.enable_spot_termination && var.eks_cluster_id != null ? true : false
  karpenter_cluster_ids   = coalescelist(var.karpenter_controller.cluster_id, [local.cluster_name])
  events = {
    health_event = {
      name        = "HealthEvent"
      description = "Karpenter interrupt - AWS health event"
      event_pattern = {
        source      = ["aws.health"]
        detail-type = ["AWS Health Event"]
      }
    }
    spot_interupt = {
      name        = "SpotInterrupt"
      description = "Karpenter interrupt - EC2 spot instance interruption warning"
      event_pattern = {
        source      = ["aws.ec2"]
        detail-type = ["EC2 Spot Instance Interruption Warning"]
      }
    }
    instance_rebalance = {
      name        = "InstanceRebalance"
      description = "Karpenter interrupt - EC2 instance rebalance recommendation"
      event_pattern = {
        source      = ["aws.ec2"]
        detail-type = ["EC2 Instance Rebalance Recommendation"]
      }
    }
    instance_state_change = {
      name        = "InstanceStateChange"
      description = "Karpenter interrupt - EC2 instance state-change notification"
      event_pattern = {
        source      = ["aws.ec2"]
        detail-type = ["EC2 Instance State-change Notification"]
      }
    }
  }
}

resource "aws_cloudwatch_event_rule" "karpenter_controller_rule" {
  for_each      = { for k, v in local.events : k => v if local.enable_spot_termination }
  name          = format("%s-%s", local.cluster_name, each.value.name)
  description   = each.value.description
  event_pattern = jsonencode(each.value.event_pattern)

  tags = merge(
    { "ClusterName" : local.cluster_name },
    var.additional_tags,
  )
}

resource "aws_cloudwatch_event_target" "karpenter_controller_target" {
  for_each = { for k, v in local.events : k => v if local.enable_spot_termination }

  rule      = aws_cloudwatch_event_rule.karpenter_controller_rule[each.key].name
  target_id = "KarpenterInterruptionQueueTarget"
  arn       = aws_sqs_queue.karpenter_controller_queue[0].arn
}

################################################################################
# Karpenter Controller Bitbucket
################################################################################

resource "bitbucket_commit_file" "karpenter_controller" {
  count     = var.create_karpenter_controller && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  filename    = "default-charts/karpenter/values.yaml"
  workspace   = var.bitbucket_workspace
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of karpenter for cluster ${local.cluster_name}"
  content = templatefile("${path.module}/templates/default-charts/karpenter.yaml", {
    container_registry = coalesce(var.karpenter_controller.container_registry, var.container_registry_default, "null")
    cluster_id         = local.cluster_name
    cluster_endpoint   = coalesce(var.eks_cluster_endpoint, "required-cluster-endpoint")
    queue_name         = "${local.cluster_name}-karpenter"
    role               = try(aws_iam_role.karpenter_controller[0].arn, var.karpenter_controller.irsa_role_arn)
    tolerations        = replace(yamlencode(coalesce(var.tolerations_default, var.karpenter_controller.tolerations, [])), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
    node_selector      = replace(yamlencode(coalesce(var.node_selector_default, var.karpenter_controller.node_selector, "{}")), "\"", "")
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "karpenter_controller_chart" {
  count     = var.create_karpenter_controller && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  filename    = "default-charts/karpenter/Chart.yaml"
  workspace   = var.bitbucket_workspace
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file chart of karpenter"
  content = templatefile("${path.module}/templates/default-charts/chart.yaml", {
    name          = "karpenter"
    version       = var.karpenter_controller.version
    helm_registry = "oci://public.ecr.aws/karpenter"
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "karpenter_node_default" {
  count     = var.create_karpenter_controller && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  filename    = "default-charts/eks-node-templates/workload.yaml"
  workspace   = var.bitbucket_workspace
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  content = templatefile("${path.module}/templates/karpenter/workload.yaml", {
    cluster_id        = local.cluster_name
    tag_key           = var.karpenter_controller.tag_key
    node_role         = coalesce(var.karpenter_controller.node_role_arn, format("%s-karpenter-eks-node-group", local.cluster_name))
    security_group_id = coalesce(var.karpenter_controller.security_group_id, "null")
    kms_arn           = coalesce(var.karpenter_controller.custom_kms_arn, var.custom_kms_arn)
  })
  commit_message = "Argocd: add file node template of karpenter"
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "karpenter_controller_custom" {
  count     = var.create_karpenter_controller && local.create_custom_value ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace   = var.bitbucket_workspace
  filename    = "default-charts/karpenter/${local.cluster_name}.yaml"
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of karpenter for cluster ${local.cluster_name}"
  content = templatefile("${path.module}/templates/custom-values/karpenter.yaml", {
    queue_name       = "${local.cluster_name}-karpenter"
    cluster_id       = local.cluster_name
    cluster_endpoint = coalesce(var.eks_cluster_endpoint, "required-cluster-endpoint")
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}
