data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "aws_kms_alias" "ecr" {
  count = var.create_ecr && var.encryption_configuration.kms_key_id == null ? 1 : 0
  name  = "alias/aws/ecr"
}

data "aws_iam_policy_document" "repository" {
  count = var.create_ecr ? 1 : 0

  statement {
    sid = "PrivateReadOnly"

    principals {
      type = "AWS"
      identifiers = coalescelist(
        concat(var.iam_principal_readonly_access, var.iam_principal_read_write_access),
        ["arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"],
      )
    }

    principals {
      type        = "Service"
      identifiers = var.service_principal_readonly_access
    }

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:DescribeImageScanFindings",
      "ecr:DescribeImages",
      "ecr:DescribeRepositories",
      "ecr:GetDownloadUrlForLayer",
      "ecr:GetLifecyclePolicy",
      "ecr:GetLifecyclePolicyPreview",
      "ecr:GetRepositoryPolicy",
      "ecr:ListImages",
      "ecr:ListTagsForResource",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
    ]
  }

  dynamic "statement" {
    for_each = length(var.service_principal_read_write_access) > 0 ? [var.service_principal_read_write_access] : []

    content {
      sid = "ServiceReadWrite"

      principals {
        type        = "Service"
        identifiers = statement.value
      }

      actions = [
        "ecr:PutImage",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload",
      ]
    }
  }

  dynamic "statement" {
    for_each = length(var.iam_principal_read_write_access) > 0 ? [var.iam_principal_read_write_access] : []

    content {
      sid = "IamReadWrite"

      principals {
        type        = "AWS"
        identifiers = statement.value
      }

      actions = [
        "ecr:PutImage",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload",
      ]
    }
  }
}
