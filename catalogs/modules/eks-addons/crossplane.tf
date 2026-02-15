################################################################################
# Crossplane IAM Role and Addon Configuration
################################################################################

################################################################################
# Crossplane IRSA Role
################################################################################

data "aws_iam_policy_document" "irsa_crossplane" {
  count = var.create_crossplane ? 1 : 0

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
        test     = "StringLike"
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:sub"
        values   = [for sa in var.crossplane.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = "StringEquals"
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "crossplane" {
  count = var.create_crossplane ? 1 : 0

  name        = substr(format("%s-crossplane-role", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "IRSA role for Crossplane"

  assume_role_policy    = data.aws_iam_policy_document.irsa_crossplane[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.additional_tags
}

################################################################################
# Crossplane Policy with ECR, S3, and IAM permissions
################################################################################

data "aws_iam_policy_document" "crossplane" {
  count = var.create_crossplane ? 1 : 0

  # ECR permissions
  statement {
    sid = "ECRPermissions"
    actions = [
      "ecr:*"
    ]
    resources = ["*"]
  }

  # ECR authentication token
  statement {
    sid       = "ECRAuthToken"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  # S3 permissions
  statement {
    sid = "S3Permissions"
    actions = [
      "s3:*"
    ]
    resources = ["*"]
  }

  # R53 Permission

  statement {
    sid = "Route53Permissions"
    actions = [
      "route53:*"
    ]
    resources = ["*"]
  }

  # IAM permissions
  statement {
    sid = "IAMPermissions"
    actions = [
      "iam:UpdateRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:UntagRole",
      "iam:UntagPolicy",
      "iam:UntagInstanceProfile",
      "iam:TagRole",
      "iam:TagPolicy",
      "iam:TagInstanceProfile",
      "iam:SetDefaultPolicyVersion",
      "iam:RemoveRoleFromInstanceProfile",
      "iam:ListRoles",
      "iam:ListRolePolicies",
      "iam:ListPolicyVersions",
      "iam:ListPolicies",
      "iam:ListInstanceProfiles",
      "iam:ListAttachedRolePolicies",
      "iam:GetRole",
      "iam:GetPolicyVersion",
      "iam:GetPolicy",
      "iam:GetInstanceProfile",
      "iam:DetachRolePolicy",
      "iam:DeleteRole",
      "iam:DeletePolicyVersion",
      "iam:DeletePolicy",
      "iam:DeleteInstanceProfile",
      "iam:CreateRole",
      "iam:CreatePolicyVersion",
      "iam:CreatePolicy",
      "iam:CreateInstanceProfile",
      "iam:AttachRolePolicy",
      "iam:AddRoleToInstanceProfile"
    ]
    resources = ["*"]
  }

  # Additional permissions for Crossplane provider operations
  statement {
    sid = "CrossplaneAdditionalPermissions"
    actions = [
      "sts:AssumeRole",
      "sts:GetCallerIdentity",
      "sts:TagSession"
    ]
    resources = ["*"]
  }
  
  statement {
    sid = "SecretmanagerReadWrite"
    actions = [
      "secretsmanager:*"
    ]
    resources = ["*"]
  }

  # KMS permissions if custom KMS ARN is provided
  dynamic "statement" {
    for_each = var.custom_kms_arn != null ? [1] : []
    content {
      sid = "KMSPermissions"
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
        "kms:CreateGrant",
        "kms:ListGrants",
        "kms:RevokeGrant"
      ]
      resources = [var.custom_kms_arn]
    }
  }
}

resource "aws_iam_policy" "crossplane" {
  count = var.create_crossplane ? 1 : 0

  name        = substr(format("%s-crossplane-policy", local.cluster_name), 0, 63)
  path        = var.role_path
  description = "IAM policy for Crossplane to manage AWS resources including ECR, S3, and IAM"
  policy      = data.aws_iam_policy_document.crossplane[0].json

  tags = var.additional_tags
}

resource "aws_iam_role_policy_attachment" "crossplane" {
  count = var.create_crossplane ? 1 : 0

  role       = aws_iam_role.crossplane[0].name
  policy_arn = aws_iam_policy.crossplane[0].arn
}

################################################################################
# Crossplane Kubernetes Resources
################################################################################
