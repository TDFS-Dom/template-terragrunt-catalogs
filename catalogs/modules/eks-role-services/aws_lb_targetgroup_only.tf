################################################################################
# {
#   provider_arn               = module.eks.oidc_provider_arn
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_aws_lb_targetgroup_only" {
  count = var.create_aws_lb_targetgroup_only ? 1 : 0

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
        values   = [for sa in var.aws_lb_targetgroup_only.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "aws_lb_targetgroup_only" {
  count = var.create_aws_lb_targetgroup_only ? 1 : 0

  name        = substr(format("%s-aws-lb-targetgroup-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions for AWS Load Balancer Controller addon in TargetGroup binding only scenario"

  assume_role_policy    = data.aws_iam_policy_document.irsa_aws_lb_targetgroup_only[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}


################################################################################
# AWS Load Balancer Controller TargetGroup Binding Only Policy
################################################################################

# https://kubernetes-sigs.github.io/aws-load-balancer-controller/v2.4/guide/targetgroupbinding/targetgroupbinding/#reference
# https://kubernetes-sigs.github.io/aws-load-balancer-controller/v2.4/deploy/installation/#setup-iam-manually
data "aws_iam_policy_document" "aws_lb_targetgroup_only" {
  count = var.create_aws_lb_targetgroup_only ? 1 : 0

  statement {
    actions = [
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeInstances",
      "ec2:DescribeVpcs",
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:RevokeSecurityGroupIngress",
      "elasticloadbalancing:DescribeTargetGroups",
      "elasticloadbalancing:DescribeTargetHealth",
      "elasticloadbalancing:ModifyTargetGroup",
      "elasticloadbalancing:ModifyTargetGroupAttributes",
      "elasticloadbalancing:RegisterTargets",
      "elasticloadbalancing:DeregisterTargets"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "aws_lb_targetgroup_only" {
  count = var.create_aws_lb_targetgroup_only ? 1 : 0

  name        = substr(format("%s-aws-lb-targetgroup-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions for AWS Load Balancer Controller addon in TargetGroup binding only scenario"
  policy      = data.aws_iam_policy_document.aws_lb_targetgroup_only[0].json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "aws_lb_targetgroup_only" {
  count = var.create_aws_lb_targetgroup_only ? 1 : 0

  role       = aws_iam_role.aws_lb_targetgroup_only[0].name
  policy_arn = aws_iam_policy.aws_lb_targetgroup_only[0].arn
}
