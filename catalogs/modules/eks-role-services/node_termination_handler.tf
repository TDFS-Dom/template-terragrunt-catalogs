################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   autoscaling_group_id       = []
#   custom_kms_arn             = ""
# }
################################################################################

data "aws_iam_policy_document" "irsa_node_termination_handler" {
  count = var.create_node_termination_handler ? 1 : 0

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
  count = var.create_node_termination_handler ? 1 : 0

  name        = substr(format("%s-node-termination-handler-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to handle node termination events via the Node Termination Handler"

  assume_role_policy    = data.aws_iam_policy_document.irsa_node_termination_handler[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# Node Termination Handler Policy
################################################################################

# https://github.com/aws/aws-node-termination-handler#5-create-an-iam-role-for-the-pods
data "aws_iam_policy_document" "node_termination_handler" {
  count = var.create_node_termination_handler ? 1 : 0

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
  count = var.create_node_termination_handler ? 1 : 0

  name        = substr(format("%s-node-termination-handler-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions to handle node termination events via the Node Termination Handler"
  policy      = data.aws_iam_policy_document.node_termination_handler[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "node_termination_handler" {
  count = var.create_node_termination_handler ? 1 : 0

  role       = aws_iam_role.node_termination_handler[0].name
  policy_arn = aws_iam_policy.node_termination_handler[0].arn
}
