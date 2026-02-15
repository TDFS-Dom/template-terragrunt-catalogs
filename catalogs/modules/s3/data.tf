data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_elb_service_account" "elb" {}

data "aws_iam_policy_document" "elb_logs_bucket_data" {
  for_each = local.create_s3 ? local.effective_buckets : {}
  statement {
    actions = [
      "s3:PutObject",
    ]

    effect = "Allow"

    principals {
      identifiers = [
        data.aws_elb_service_account.elb.arn
      ]
      type = "AWS"
    }

    resources = [
      "${aws_s3_bucket.s3_bucket[each.key].arn}/*",
    ]

    sid = "ELBLogs"
  }

  statement {
    sid = "AWSLogDeliveryWrite"

    actions = [
      "s3:PutObject"
    ]

    effect = "Allow"

    principals {
      identifiers = ["delivery.logs.amazonaws.com"]
      type        = "Service"
    }

    resources = [
      "${aws_s3_bucket.s3_bucket[each.key].arn}/*",
    ]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }

  statement {
    sid = "AWSLogDeliveryAclCheck"
    actions = [
      "s3:GetBucketAcl"
    ]
    effect = "Allow"
    principals {
      identifiers = ["delivery.logs.amazonaws.com"]
      type        = "Service"
    }
    resources = [
      aws_s3_bucket.s3_bucket[each.key].arn,
    ]
  }
}

data "aws_iam_policy_document" "combined" {
  for_each = local.create_s3 ? local.effective_buckets : {}

  source_policy_documents = compact([
    each.value.policy != null ? each.value.policy : "",
  ])
}

# Replication 
data "aws_iam_policy_document" "assume_role" {
  count = local.enable_replication && var.create_replication_role ? 1 : 0

  statement {
    effect = "Allow"

    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com", "batchoperations.s3.amazonaws.com"]
    }
  }
}


data "aws_iam_policy_document" "bucket_repliation_policy" {
  count = local.enable_replication && var.create_replication_role ? 1 : 0

  statement {
    effect = "Allow"
    actions = [
      "s3:GetReplicationConfiguration",
      "s3:ListBucket"
    ]

    resources = [
      coalesce("arn:aws:s3:::${coalesce(var.no_prefix_postfix_bucket_name ? var.s3_bucket_name : local.s3_bucket_name, "*")}", coalesce(var.source_s3_bucket_arn, "*"))
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "s3:GetObjectVersionForReplication",
      "s3:GetObjectVersionAcl",
      "s3:GetObjectVersionTagging",
      "s3:GetObjectVersion"
    ]

    resources = [
      coalesce("arn:aws:s3:::${coalesce(var.no_prefix_postfix_bucket_name ? var.s3_bucket_name : local.s3_bucket_name, "*")}/*", "${coalesce(var.source_s3_bucket_arn, "*")}/*")
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "s3:ReplicateObject",
      "s3:ReplicateDelete",
      "s3:ReplicateTags"
    ]

    resources = [
      "arn:aws:s3:::${coalesce(local.destination_bucket_name, "*")}/*",
    ]
  }
}
