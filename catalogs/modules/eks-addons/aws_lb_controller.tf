################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_aws_lb_controller" {
  count = var.create_aws_lb_controller && local.aws_lb_controller_helm.irsa_role_arn == null ? 1 : 0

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
        values   = [for sa in local.aws_lb_controller_helm.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "aws_lb_controller" {
  count = var.create_aws_lb_controller && local.aws_lb_controller_helm.irsa_role_arn == null ? 1 : 0

  name = substr(format("%s-aws-lb-controller-role", local.cluster_name), 0, 63)

  path        = var.role_path
  description = "Provides permissions for AWS Load Balancer Controller"

  assume_role_policy    = data.aws_iam_policy_document.irsa_aws_lb_controller[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.additional_tags
}

################################################################################
# AWS Load Balancer Controller Policy
################################################################################

# https://github.com/kubernetes-sigs/aws-load-balancer-controller/blob/main/docs/install/iam_policy.json
data "aws_iam_policy_document" "aws_lb_controller" {
  count = var.create_aws_lb_controller && local.aws_lb_controller_helm.irsa_role_arn == null ? 1 : 0

  statement {
    actions   = ["iam:CreateServiceLinkedRole"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "iam:AWSServiceName"
      values   = ["elasticloadbalancing.${local.dns_suffix}"]
    }
  }

  statement {
    actions = [
      "ec2:DescribeAccountAttributes",
      "ec2:DescribeAddresses",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeInternetGateways",
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcPeeringConnections",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeInstances",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeTags",
      "ec2:GetCoipPoolUsage",
      "ec2:DescribeCoipPools",
      "ec2:DescribeRouteTables",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeFlowLogs",
      "ec2:RunInstances",
      "ec2:DeleteLaunchTemplate",
      "eks:DescribeCluster",
      "elasticloadbalancing:SetRulePriorities",
      "elasticloadbalancing:DescribeLoadBalancers",
      "elasticloadbalancing:DescribeListenerAttributes",
      "elasticloadbalancing:DescribeLoadBalancerAttributes",
      "elasticloadbalancing:DescribeListeners",
      "elasticloadbalancing:DescribeListenerCertificates",
      "elasticloadbalancing:DescribeSSLPolicies",
      "elasticloadbalancing:DescribeRules",
      "elasticloadbalancing:DescribeTargetGroups",
      "elasticloadbalancing:DescribeTargetGroupAttributes",
      "elasticloadbalancing:DescribeTargetHealth",
      "elasticloadbalancing:DescribeTags",
    ]
    resources = ["*"]
  }

  statement {
    actions = [
      "cognito-idp:DescribeUserPoolClient",
      "acm:ListCertificates",
      "acm:DescribeCertificate",
      "iam:ListServerCertificates",
      "iam:GetServerCertificate",
      "waf-regional:GetWebACL",
      "waf-regional:GetWebACLForResource",
      "waf-regional:AssociateWebACL",
      "waf-regional:DisassociateWebACL",
      "wafv2:GetWebACL",
      "wafv2:GetWebACLForResource",
      "wafv2:AssociateWebACL",
      "wafv2:DisassociateWebACL",
      "shield:GetSubscriptionState",
      "shield:DescribeProtection",
      "shield:CreateProtection",
      "shield:DeleteProtection",
    ]
    resources = ["*"]
  }

  statement {
    actions = [
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:RevokeSecurityGroupIngress",
      "ec2:CreateSecurityGroup",
    ]
    resources = ["*"]
  }

  statement {
    actions   = ["ec2:CreateTags"]
    resources = ["arn:${local.partition}:ec2:*:*:security-group/*"]

    condition {
      test     = "StringEquals"
      variable = "ec2:CreateAction"
      values   = ["CreateSecurityGroup"]
    }

    condition {
      test     = "Null"
      variable = "aws:RequestTag/elbv2.k8s.aws/cluster"
      values   = ["false"]
    }
  }

  statement {
    actions = [
      "ec2:CreateTags",
      "ec2:DeleteTags",
    ]
    resources = ["arn:${local.partition}:ec2:*:*:security-group/*"]

    condition {
      test     = "Null"
      variable = "aws:RequestTag/elbv2.k8s.aws/cluster"
      values   = ["true"]
    }

    condition {
      test     = "Null"
      variable = "aws:ResourceTag/elbv2.k8s.aws/cluster"
      values   = ["false"]
    }
  }

  statement {
    actions = [
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:RevokeSecurityGroupIngress",
      "ec2:DeleteSecurityGroup",
    ]
    resources = ["*"]

    condition {
      test     = "Null"
      variable = "aws:ResourceTag/elbv2.k8s.aws/cluster"
      values   = ["false"]
    }
  }

  statement {
    actions = [
      "elasticloadbalancing:AddTags",
      "elasticloadbalancing:CreateLoadBalancer",
      "elasticloadbalancing:CreateTargetGroup",
    ]
    resources = ["*"]

    condition {
      test     = "Null"
      variable = "aws:RequestTag/elbv2.k8s.aws/cluster"
      values   = ["false"]
    }
  }

  statement {
    actions = [
      "elasticloadbalancing:AddTags",
      "elasticloadbalancing:CreateListener",
      "elasticloadbalancing:DeleteListener",
      "elasticloadbalancing:CreateRule",
      "elasticloadbalancing:DeleteRule",
    ]
    resources = ["*"]
  }

  statement {
    actions = [
      "elasticloadbalancing:AddTags",
      "elasticloadbalancing:RemoveTags",
    ]
    resources = [
      "arn:${local.partition}:elasticloadbalancing:*:*:targetgroup/*/*",
      "arn:${local.partition}:elasticloadbalancing:*:*:loadbalancer/net/*/*",
      "arn:${local.partition}:elasticloadbalancing:*:*:loadbalancer/app/*/*",
    ]

    condition {
      test     = "Null"
      variable = "aws:RequestTag/elbv2.k8s.aws/cluster"
      values   = ["true"]
    }

    condition {
      test     = "Null"
      variable = "aws:ResourceTag/elbv2.k8s.aws/cluster"
      values   = ["false"]
    }
  }

  statement {
    actions = [
      "elasticloadbalancing:AddTags",
      "elasticloadbalancing:RemoveTags",
    ]
    resources = [
      "arn:${local.partition}:elasticloadbalancing:*:*:listener/net/*/*/*",
      "arn:${local.partition}:elasticloadbalancing:*:*:listener/app/*/*/*",
      "arn:${local.partition}:elasticloadbalancing:*:*:listener-rule/net/*/*/*",
      "arn:${local.partition}:elasticloadbalancing:*:*:listener-rule/app/*/*/*",
    ]
  }

  statement {
    actions = [
      "elasticloadbalancing:ModifyLoadBalancerAttributes",
      "elasticloadbalancing:SetIpAddressType",
      "elasticloadbalancing:SetSecurityGroups",
      "elasticloadbalancing:SetSubnets",
      "elasticloadbalancing:DeleteLoadBalancer",
      "elasticloadbalancing:ModifyTargetGroup",
      "elasticloadbalancing:ModifyTargetGroupAttributes",
      "elasticloadbalancing:DeleteTargetGroup",
    ]
    resources = ["*"]

    condition {
      test     = "Null"
      variable = "aws:ResourceTag/elbv2.k8s.aws/cluster"
      values   = ["false"]
    }
  }

  statement {
    actions = [
      "elasticloadbalancing:AddTags"
    ]
    resources = [
      "arn:${local.partition}:elasticloadbalancing:*:*:targetgroup/*/*",
      "arn:${local.partition}:elasticloadbalancing:*:*:loadbalancer/net/*/*",
      "arn:${local.partition}:elasticloadbalancing:*:*:loadbalancer/app/*/*",
    ]

    condition {
      test     = "StringEquals"
      variable = "elasticloadbalancing:CreateAction"
      values = [
        "CreateTargetGroup",
        "CreateLoadBalancer",
      ]
    }

    condition {
      test     = "Null"
      variable = "aws:RequestTag/elbv2.k8s.aws/cluster"
      values   = ["false"]
    }
  }

  statement {
    actions = [
      "elasticloadbalancing:RegisterTargets",
      "elasticloadbalancing:DeregisterTargets",
    ]
    resources = ["arn:${local.partition}:elasticloadbalancing:*:*:targetgroup/*/*"]
  }

  statement {
    actions = [
      "elasticloadbalancing:SetWebAcl",
      "elasticloadbalancing:ModifyListener",
      "elasticloadbalancing:AddListenerCertificates",
      "elasticloadbalancing:RemoveListenerCertificates",
      "elasticloadbalancing:ModifyRule",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "aws_lb_controller" {
  count = var.create_aws_lb_controller && local.aws_lb_controller_helm.irsa_role_arn == null ? 1 : 0

  name        = substr(format("%s-aws-lb-controller-policy", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "Provides permissions for AWS Load Balancer Controller addon"
  policy      = data.aws_iam_policy_document.aws_lb_controller[0].json

  tags = var.additional_tags
}

resource "aws_iam_role_policy_attachment" "aws_lb_controller" {
  count = var.create_aws_lb_controller && local.aws_lb_controller_helm.irsa_role_arn == null ? 1 : 0

  role       = aws_iam_role.aws_lb_controller[0].name
  policy_arn = aws_iam_policy.aws_lb_controller[0].arn
}

################################################################################
# Bitbucket
################################################################################

# resource "bitbucket_commit_file" "aws_lb_controller" {
#   count     = var.create_aws_lb_controller && var.create_bitbucket_repo ? 1 : 0
#   repo_slug   = var.bitbucket_repo.name
#   filename    = "default-charts/aws-load-balancer-controller/values.yaml"
#   workspace   = var.bitbucket_workspace
#   branch      = var.bitbucket_repo.branch
#   commit_author  = var.bitbucket_repo.commit_author
#   commit_message = "Argocd: add file values of aws-load-balancer-controller"
#   content = templatefile("${path.module}/templates/default-charts/aws-load-balancer-controller.yaml", {
#     container_registry = coalesce(local.aws_lb_controller_helm.container_registry, var.container_registry_default, "null")
#     cluster_id         = local.cluster_name
#     security_group_id  = coalesce(local.aws_lb_controller_helm.security_group_id, "null")
#     vpc_id             = coalesce(var.vpc_id, "required-vpc-id")
#     region             = var.aws_region
#     role               = try(aws_iam_role.aws_lb_controller[0].arn, local.aws_lb_controller_helm.irsa_role_arn)
#     tolerations        = replace(yamlencode(coalesce(var.tolerations_default, local.aws_lb_controller_helm.tolerations, [])), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
#     node_selector      = replace(yamlencode(coalesce(var.node_selector_default, local.aws_lb_controller_helm.node_selector, "{}")), "\"", "")
#   })
#   lifecycle {
#     ignore_changes = [
#       content,
#     ]
#   }
# }

# resource "bitbucket_commit_file" "aws_lb_controller_chart" {
#   count     = var.create_aws_lb_controller && var.create_bitbucket_repo ? 1 : 0
#   repo_slug   = var.bitbucket_repo.name
#   workspace   = var.bitbucket_workspace
#   filename    = "default-charts/aws-load-balancer-controller/Chart.yaml"
#   branch      = var.bitbucket_repo.branch
#   commit_author  = var.bitbucket_repo.commit_author
#   commit_message = "Argocd: add file chart of aws-load-balancer-controller"
#   content = templatefile("${path.module}/templates/default-charts/chart.yaml", {
#     name          = "aws-load-balancer-controller"
#     version       = local.aws_lb_controller_helm.version
#     helm_registry = "https://aws.github.io/eks-charts"
#   })
#   lifecycle {
#     ignore_changes = [
#       content,
#     ]
#   }
# }

# resource "bitbucket_commit_file" "aws_lb_controller_custom" {
#   count     = var.create_aws_lb_controller && local.create_custom_value ? 1 : 0
#   repo_slug   = var.bitbucket_repo.name
#   filename    = "default-charts/aws-load-balancer-controller/${local.cluster_name}.yaml"
#   workspace   = var.bitbucket_workspace
#   branch      = var.bitbucket_repo.branch
#   commit_author  = var.bitbucket_repo.commit_author
#   commit_message = "Argocd: add file values of aws-load-balancer-controller for cluster ${local.cluster_name}"
#   content = templatefile("${path.module}/templates/custom-values/aws-load-balancer-controller.yaml", {
#     cluster_id = local.cluster_name
#     vpc_id     = coalesce(var.vpc_id, "required-vpc-id")
#   })
#   lifecycle {
#     ignore_changes = [
#       content,
#     ]
#   }
# }


resource "helm_release" "aws_lb_controller" {
  count               = var.create_aws_lb_controller ? 1 : 0
  name                = local.aws_lb_controller_helm.name
  repository          = local.aws_lb_controller_helm.repository
  chart               = local.aws_lb_controller_helm.chart
  version             = local.aws_lb_controller_helm.version
  namespace           = local.namespace_default.argocd
  timeout             = 600
  cleanup_on_fail     = true
  reuse_values        = true
  reset_values        = true

  set = [

    {
      name  = "clusterName"
      value = local.cluster_name
    },
    {
      name  = "serviceAccount.create"
      value = "true"
    },
    {
      name  = "serviceAccount.name"
      value = "aws-load-balancer-controller"
    },
    {
      name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
      value = aws_iam_role.aws_lb_controller[0].arn
    },
    {
      name  = "tolerations[0].key"
      value = "CriticalAddonsOnly"
    },
    {
      name  = "tolerations[0].operator"
      value = "Exists"
    }
  ]
}
