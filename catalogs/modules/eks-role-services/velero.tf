################################################################################
# {
#   namespace_service_accounts = ["default:my-app", "canary:my-app"]
#   s3_bucket_arns             = ["*"]
# }
################################################################################

data "aws_iam_policy_document" "irsa_velero" {
  count = var.create_velero ? 1 : 0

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
        values   = [for sa in var.velero.namespace_service_accounts : "system:serviceaccount:${sa}"]
      }

      condition {
        test     = var.assume_role_condition_test
        variable = "${replace(statement.value, "/^(.*provider/)/", "")}:aud"
        values   = var.sts_endpoints
      }
    }
  }
}

resource "aws_iam_role" "velero" {
  count = var.create_velero ? 1 : 0

  name        = substr(format("%s-velero-role", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides Velero permissions to backup and restore cluster resources"

  assume_role_policy    = data.aws_iam_policy_document.irsa_velero[0].json
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.role_permissions_boundary_arn
  force_detach_policies = var.force_detach_policies

  tags = var.tags

}

################################################################################
# Velero Policy
################################################################################

# https://github.com/vmware-tanzu/velero-plugin-for-aws#set-permissions-for-velero
data "aws_iam_policy_document" "velero" {
  count = var.create_velero ? 1 : 0

  statement {
    sid = "Ec2ReadWrite"
    actions = [
      "ec2:DescribeVolumes",
      "ec2:DescribeSnapshots",
      "ec2:CreateTags",
      "ec2:CreateVolume",
      "ec2:CreateSnapshot",
      "ec2:DeleteSnapshot",
    ]
    resources = ["*"]
  }

  statement {
    sid = "S3ReadWrite"
    actions = [
      "s3:GetObject",
      "s3:DeleteObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts",
    ]
    resources = distinct([for bucket in var.velero.s3_bucket_arns : bucket != "*" ? "${bucket}/*" : "*"])
  }

  statement {
    sid = "S3List"
    actions = [
      "s3:ListBucket",
    ]
    resources = var.velero.s3_bucket_arns
  }

  dynamic "statement" {
    for_each = var.velero.custom_kms_arn != null || var.custom_kms_arn != null ? [1] : []
    content {
      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
      ]
      resources = [coalesce(var.velero.custom_kms_arn, var.custom_kms_arn)]
    }
  }
}

resource "aws_iam_policy" "velero" {
  count = var.create_velero ? 1 : 0

  name        = substr(format("%s-velero-policy", local.project_name), 0, 63)
  path        = var.role_path
  description = "Provides Velero permissions to backup and restore cluster resources"
  policy      = data.aws_iam_policy_document.velero[0].json

  tags = var.tags

}

resource "aws_iam_role_policy_attachment" "velero" {
  count = var.create_velero ? 1 : 0

  role       = aws_iam_role.velero[0].name
  policy_arn = aws_iam_policy.velero[0].arn
}
