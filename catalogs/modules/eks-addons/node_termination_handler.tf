################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   autoscaling_group_id       = []
#   custom_kms_arn             = ""
# }
################################################################################

data "aws_iam_policy_document" "irsa_node_termination_handler" {
  count = var.create_node_termination_handler && var.node_termination_handler.irsa_role_arn == null ? 1 : 0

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
        values   = [for sa in var.node_termination_handler.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "node_termination_handler" {
  count = var.create_node_termination_handler && var.node_termination_handler.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-node-termination-handler-role", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to handle node termination events via the Node Termination Handler"

  assume_role_policy    = data.aws_iam_policy_document.irsa_node_termination_handler[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.additional_tags

}

################################################################################
# Node Termination Handler Policy
################################################################################

# https://github.com/aws/aws-node-termination-handler#5-create-an-iam-role-for-the-pods
data "aws_iam_policy_document" "node_termination_handler" {
  count = var.create_node_termination_handler && var.node_termination_handler.irsa_role_arn == null ? 1 : 0

  statement {
    actions = [
      "autoscaling:CompleteLifecycleAction",
      "autoscaling:DescribeAutoScalingInstances",
      "autoscaling:DescribeTags",
      "ec2:DescribeInstances",
      "sqs:DeleteMessage",
      "sqs:ReceiveMessage",
    ]
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = var.node_termination_handler.custom_kms_arn != null || var.custom_kms_arn != null ? [1] : []
    content {
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
      ]
      resources = [coalesce(var.node_termination_handler.custom_kms_arn, var.custom_kms_arn)]
    }
  }
}


resource "aws_iam_policy" "node_termination_handler" {
  count = var.create_node_termination_handler && var.node_termination_handler.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-node-termination-handler-policy", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to handle node termination events via the Node Termination Handler"
  policy      = data.aws_iam_policy_document.node_termination_handler[0].json

  tags = var.additional_tags
}

resource "aws_iam_role_policy_attachment" "node_termination_handler" {
  count = var.create_node_termination_handler && var.node_termination_handler.irsa_role_arn == null ? 1 : 0

  role       = aws_iam_role.node_termination_handler[0].name
  policy_arn = aws_iam_policy.node_termination_handler[0].arn
}

################################################################################
# Node Termination Handler SQS
################################################################################

data "aws_iam_policy_document" "aws_node_termination_handler_events" {
  count = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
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
      aws_sqs_queue.aws_node_termination_handler[0].arn
    ]
  }
  dynamic "statement" {
    for_each = var.node_termination_handler.custom_kms_arn != null || var.custom_kms_arn != null ? [1] : []
    content {
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
      ]
      resources = [coalesce(var.node_termination_handler.custom_kms_arn, var.custom_kms_arn)]
    }
  }
}

resource "aws_sqs_queue" "aws_node_termination_handler" {
  count = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  name  = "${local.cluster_name}-node-termination-handler"

  kms_master_key_id = coalesce(var.node_termination_handler.custom_kms_arn, var.custom_kms_arn)

  tags = var.additional_tags
}

resource "aws_sqs_queue_policy" "aws_node_termination_handler_queue_policy" {
  count     = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  queue_url = aws_sqs_queue.aws_node_termination_handler[0].id
  policy    = data.aws_iam_policy_document.aws_node_termination_handler_events[0].json
}

################################################################################
# ASG LifeCycle
################################################################################

resource "aws_autoscaling_lifecycle_hook" "aws_node_termination_handler" {
  count                  = var.create_node_termination_handler && var.eks_cluster_id != null ? length(var.node_termination_handler.autoscaling_group_id) : 0
  name                   = format("%s-node-termination-handler", local.cluster_name)
  autoscaling_group_name = var.node_termination_handler.autoscaling_group_id[count.index]
  lifecycle_transition   = "autoscaling:EC2_INSTANCE_TERMINATING"
  heartbeat_timeout      = 300
  default_result         = "CONTINUE"
  # notification_target_arn = aws_sqs_queue.aws_node_termination_handler[0].arn
  # role_arn                = aws_sqs_queue.aws_node_termination_handler[0].arn
}

resource "aws_autoscaling_group_tag" "aws_node_termination_handler_tag" {
  count = var.create_node_termination_handler && var.eks_cluster_id != null ? length(var.node_termination_handler.autoscaling_group_id) : 0

  autoscaling_group_name = var.node_termination_handler.autoscaling_group_id[count.index]

  tag {
    key   = "aws-node-termination-handler/managed"
    value = "true"

    propagate_at_launch = true
  }
}

################################################################################
# Amazon EventBridge Rules
################################################################################

resource "aws_cloudwatch_event_rule" "aws_node_termination_handler_asg" {
  count       = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  name        = format("%s-asg-termination", local.cluster_name)
  description = "EC2 Instance-terminate Lifecycle Action Rule"
  event_pattern = jsonencode(
    {
      "source" : [
        "aws.autoscaling"
      ],
      "detail-type" : [
        "EC2 Instance-terminate Lifecycle Action"
      ]
    }
  )
}

resource "aws_cloudwatch_event_target" "aws_node_termination_handler_asg" {
  count     = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  target_id = format("%s-asg-termination", local.cluster_name)
  rule      = aws_cloudwatch_event_rule.aws_node_termination_handler_asg[0].name
  arn       = aws_sqs_queue.aws_node_termination_handler[0].arn
}

resource "aws_cloudwatch_event_rule" "aws_node_termination_handler_spot" {
  count       = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  name        = format("%s-spot-termination", local.cluster_name)
  description = "EC2 Spot Instance Interruption Warning Rule"
  event_pattern = jsonencode(
    {
      "source" : [
        "aws.ec2"
      ],
      "detail-type" : [
        "EC2 Spot Instance Interruption Warning"
      ]
    }
  )
}

resource "aws_cloudwatch_event_target" "aws_node_termination_handler_spot" {
  count     = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  target_id = format("%s-spot-termination", local.cluster_name)
  rule      = aws_cloudwatch_event_rule.aws_node_termination_handler_spot[0].name
  arn       = aws_sqs_queue.aws_node_termination_handler[0].arn
}

resource "aws_cloudwatch_event_rule" "aws_node_termination_handler_rebalance" {
  count       = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  name        = format("%s-rebalance", local.cluster_name)
  description = "EC2 Instance Rebalance Recommendation Rule"
  event_pattern = jsonencode(
    {
      "source" : [
        "aws.ec2"
      ],
      "detail-type" : [
        "EC2 Instance Rebalance Recommendation"
      ]
    }
  )
}

resource "aws_cloudwatch_event_target" "aws_node_termination_handler_rebalance" {
  count     = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  target_id = format("%s-rebalance", local.cluster_name)
  rule      = aws_cloudwatch_event_rule.aws_node_termination_handler_rebalance[0].name
  arn       = aws_sqs_queue.aws_node_termination_handler[0].arn
}

resource "aws_cloudwatch_event_rule" "aws_node_termination_handler_instance_state_change" {
  count       = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  name        = format("%s-instance-state-change", local.cluster_name)
  description = "EC2 Instance State-change Notification Rule"
  event_pattern = jsonencode(
    {
      "source" : [
        "aws.ec2"
      ],
      "detail-type" : [
        "EC2 Instance State-change Notification"
      ]
    }
  )
}

resource "aws_cloudwatch_event_target" "aws_node_termination_handler_instance_state_change" {
  count     = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  target_id = format("%s-instance-state-change", local.cluster_name)
  rule      = aws_cloudwatch_event_rule.aws_node_termination_handler_instance_state_change[0].name
  arn       = aws_sqs_queue.aws_node_termination_handler[0].arn
}

resource "aws_cloudwatch_event_rule" "aws_node_termination_handler_scheduled_change" {
  count       = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  name        = format("%s-scheduled-change", local.cluster_name)
  description = "AWS Health Event Rule"
  event_pattern = jsonencode(
    {
      "source" : [
        "aws.health"
      ],
      "detail-type" : [
        "AWS Health Event"
      ],
      "detail" : {
        "service" : [
          "EC2"
        ],
        "eventTypeCategory" : [
          "scheduledChange"
        ]
      }
    }
  )
}

resource "aws_cloudwatch_event_target" "aws_node_termination_handler_scheduled_change" {
  count     = var.create_node_termination_handler && var.eks_cluster_id != null ? 1 : 0
  target_id = format("%s-scheduled-change", local.cluster_name)
  rule      = aws_cloudwatch_event_rule.aws_node_termination_handler_scheduled_change[0].name
  arn       = aws_sqs_queue.aws_node_termination_handler[0].arn
}

resource "bitbucket_commit_file" "node_termination_handler" {
  count     = var.create_node_termination_handler && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace   = var.bitbucket_workspace
  filename    = "default-charts/aws-node-termination-handler/values.yaml"
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of aws-node-termination-handler"
  content = templatefile("${path.module}/templates/default-charts/aws-node-termination-handler.yaml", {
    container_registry = coalesce(var.node_termination_handler.container_registry, var.container_registry_default, "null")
    region             = var.aws_region
    role               = try(aws_iam_role.node_termination_handler[0].arn, var.node_termination_handler.irsa_role_arn)
    queue_url          = "https://sqs.${var.aws_region}.amazonaws.com/${local.account_id}/${local.cluster_name}-node-termination-handler"
    tolerations        = replace(yamlencode(coalesce(var.tolerations_default, var.node_termination_handler.tolerations, [])), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
    node_selector      = replace(yamlencode(coalesce(var.node_selector_default, var.node_termination_handler.node_selector, "{}")), "\"", "")
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "node_termination_handler_chart" {
  count     = var.create_node_termination_handler && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace   = var.bitbucket_workspace
  filename    = "default-charts/aws-node-termination-handler/Chart.yaml"
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file chart of aws-node-termination-handler"
  content = templatefile("${path.module}/templates/default-charts/chart.yaml", {
    name          = "aws-node-termination-handler"
    version       = var.node_termination_handler.version
    helm_registry = "https://aws.github.io/eks-charts/"
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "node_termination_handler_custom" {
  count     = var.create_node_termination_handler && local.create_custom_value ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace   = var.bitbucket_workspace
  filename    = "default-charts/aws-node-termination-handler/${local.cluster_name}.yaml"
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file custom values of aws-node-termination-handler"
  content = templatefile("${path.module}/templates/custom-values/aws-node-termination-handler.yaml", {
    queue_url = try(aws_sqs_queue.aws_node_termination_handler[0].url, "https://sqs.${var.aws_region}.amazonaws.com/${local.account_id}/${local.cluster_name}-node-termination-handler")
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}
