################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   ssm_parameter_arns         = ["arn:aws:ssm:*:*:parameter/aws/service/*"]
#   cluster_id                 = ["*"]
#   sqs_queue_arn              = null
#   tag_key                    = "karpenter.sh/discovery"
#   subnet_ids                 = []
# }
################################################################################

data "aws_iam_policy_document" "irsa_karpenter_controller" {
  count = var.create_karpenter_controller ? 1 : 0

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
  count = var.create_karpenter_controller ? 1 : 0

  name        = substr(format("%s-karpenter-controller-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to automatically provisions new nodes via the Karpenter"

  assume_role_policy    = data.aws_iam_policy_document.irsa_karpenter_controller[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# Karpenter Controller Policy
################################################################################

# curl -fsSL https://karpenter.sh/v0.6.1/getting-started/cloudformation.yaml
data "aws_iam_policy_document" "karpenter_controller" {
  count = var.create_karpenter_controller ? 1 : 0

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
      "ec2:TerminateInstances",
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
      values   = var.karpenter_controller.cluster_id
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
      values   = var.karpenter_controller.cluster_id
    }
  }

  statement {
    actions = ["ec2:RunInstances"]
    resources = [
      "arn:${local.partition}:ec2:*::image/*",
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
    resources = [for id in var.karpenter_controller.cluster_id : "arn:${local.partition}:eks:*:${local.account_id}:cluster/${id}"]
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
      resources = [coalesce(var.karpenter_controller.sqs_queue_arn, "arn:${local.partition}:sqs:*:${local.account_id}:*")]
    }
  }
}

resource "aws_iam_policy" "karpenter_controller" {
  count = var.create_karpenter_controller ? 1 : 0

  name        = substr(format("%s-karpenter-controller-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to automatically provisions new nodes via the Karpenter"
  policy      = data.aws_iam_policy_document.karpenter_controller[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "karpenter_controller" {
  count = var.create_karpenter_controller ? 1 : 0

  role       = aws_iam_role.karpenter_controller[0].name
  policy_arn = aws_iam_policy.karpenter_controller[0].arn
}
