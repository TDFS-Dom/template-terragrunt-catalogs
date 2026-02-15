resource "aws_s3_bucket" "s3_bucket" {
  for_each            = local.create_s3 ? local.effective_buckets : {}
  bucket              = local.bucket_names[each.key]
  object_lock_enabled = each.value.object_lock_enabled
  force_destroy       = each.value.force_destroy

  tags = merge(
    var.tags,
    each.value.tags
  )

}

resource "aws_s3_bucket_public_access_block" "public_block" {
  for_each                = local.create_s3 ? local.effective_buckets : {}
  bucket                  = aws_s3_bucket.s3_bucket[each.key].id
  block_public_acls       = lookup(each.value.public_access_block, "block_public_acls", true)
  block_public_policy     = lookup(each.value.public_access_block, "block_public_policy", true)
  restrict_public_buckets = lookup(each.value.public_access_block, "restrict_public_buckets", true)
  ignore_public_acls      = lookup(each.value.public_access_block, "ignore_public_acls", true)
  depends_on = [
    aws_s3_bucket.s3_bucket
  ]
}

resource "aws_s3_bucket_logging" "logging" {
  for_each      = { for k, v in local.effective_buckets : k => v if local.create_s3 && v.server_access_logging != null }
  bucket        = aws_s3_bucket.s3_bucket[each.key].id
  target_bucket = each.value.server_access_logging.target_bucket
  target_prefix = each.value.server_access_logging.target_prefix
}

resource "aws_s3_bucket_versioning" "versioning" {
  for_each = local.create_s3 ? local.effective_buckets : {}
  bucket   = aws_s3_bucket.s3_bucket[each.key].id
  
  versioning_configuration {
    status = each.value.versioning.status ? "Enabled" : "Disabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "server_side_encryption" {
  for_each = local.create_s3 ? local.effective_buckets : {}
  bucket   = aws_s3_bucket.s3_bucket[each.key].id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = each.value.kms_key_arn
      sse_algorithm     = each.value.sse_algorithm
    }
  }
}

resource "aws_s3_bucket_cors_configuration" "cors_configuration" {
  for_each = {
    for k, v in local.effective_buckets : k => v 
    if local.create_s3 && length(try(jsondecode(v.cors_rule), v.cors_rule)) > 0
  }

  bucket = aws_s3_bucket.s3_bucket[each.key].id

  dynamic "cors_rule" {
    for_each = try(jsondecode(each.value.cors_rule), each.value.cors_rule)

    content {
      id              = try(cors_rule.value.id, null)
      allowed_methods = cors_rule.value.allowed_methods
      allowed_origins = cors_rule.value.allowed_origins
      allowed_headers = try(cors_rule.value.allowed_headers, null)
      expose_headers  = try(cors_rule.value.expose_headers, null)
      max_age_seconds = try(cors_rule.value.max_age_seconds, null)
    }
  }
}

resource "aws_s3_bucket_policy" "policy" {
  for_each = local.create_s3 ? local.effective_buckets : {}
  bucket   = aws_s3_bucket.s3_bucket[each.key].id
  policy   = data.aws_iam_policy_document.combined[each.key].json
}

resource "aws_s3_bucket_metric" "metric" {
  for_each = merge([
    for bucket_key, bucket_config in local.effective_buckets : {
      for metric_key, metric_config in try(jsondecode(bucket_config.metric_configuration), bucket_config.metric_configuration) :
      "${bucket_key}-${metric_key}" => {
        bucket_key    = bucket_key
        metric_config = metric_config
      }
    } if local.create_s3
  ]...)

  name   = each.value.metric_config.name
  bucket = aws_s3_bucket.s3_bucket[each.value.bucket_key].id

  dynamic "filter" {
    for_each = length(try(flatten([each.value.metric_config.filter]), [])) == 0 ? [] : [true]
    content {
      prefix = try(each.value.metric_config.filter.prefix, null)
      tags   = try(each.value.metric_config.filter.tags, null)
    }
  }
}

resource "aws_s3_bucket_acl" "bucket_acl" {
  for_each = {
    for k, v in local.effective_buckets : k => v 
    if local.create_s3 && (v.acl != null || length(try(jsondecode(v.acl_grant), v.acl_grant)) > 0)
  }

  bucket = aws_s3_bucket.s3_bucket[each.key].id

  acl = each.value.acl

  dynamic "access_control_policy" {
    for_each = length(try(jsondecode(each.value.acl_grant), each.value.acl_grant)) > 0 ? [true] : []

    content {
      dynamic "grant" {
        for_each = try(jsondecode(each.value.acl_grant), each.value.acl_grant)

        content {
          permission = grant.value.permission

          grantee {
            type          = grant.value.type
            id            = try(grant.value.id, null)
            uri           = try(grant.value.uri, null)
            email_address = try(grant.value.email, null)
          }
        }
      }

      owner {
        id           = try(var.owner["id"], data.aws_canonical_user_id.this.id)
        display_name = try(var.owner["display_name"], null)
      }
    }
  }
  depends_on = [aws_s3_bucket_ownership_controls.s3_bucket_acl_ownership]
}

resource "aws_s3_bucket_ownership_controls" "s3_bucket_acl_ownership" {
  for_each = {
    for k, v in local.effective_buckets : k => v 
    if local.create_s3 && v.control_object_ownership
  }

  bucket = aws_s3_bucket.s3_bucket[each.key].id

  rule {
    object_ownership = each.value.object_ownership
  }
}

resource "aws_s3_bucket_notification" "notification" {
  count       = length(var.lambda_notifications) > 0 || length(var.sqs_notifications) > 0 || length(var.sns_notifications) > 0 ? 1 : 0
  bucket      = aws_s3_bucket.s3_bucket[0].id
  eventbridge = var.eventbridge

  dynamic "lambda_function" {
    for_each = var.lambda_notifications

    content {
      id                  = lambda_function.key
      lambda_function_arn = lambda_function.value.function_arn
      events              = lambda_function.value.events
      filter_prefix       = try(lambda_function.value.filter_prefix, null)
      filter_suffix       = try(lambda_function.value.filter_suffix, null)
    }
  }

  dynamic "queue" {
    for_each = var.sqs_notifications

    content {
      id            = queue.key
      queue_arn     = queue.value.queue_arn
      events        = queue.value.events
      filter_prefix = try(queue.value.filter_prefix, null)
      filter_suffix = try(queue.value.filter_suffix, null)
    }
  }

  dynamic "topic" {
    for_each = var.sns_notifications

    content {
      id            = topic.key
      topic_arn     = topic.value.topic_arn
      events        = topic.value.events
      filter_prefix = try(topic.value.filter_prefix, null)
      filter_suffix = try(topic.value.filter_suffix, null)
    }
  }
}

## Object lock configuration 
resource "aws_s3_bucket_object_lock_configuration" "s3_object_lock_configuration" {
  for_each = {
    for k, v in local.effective_buckets : k => v 
    if local.create_s3 && v.object_lock_enabled && try(var.object_lock_configuration.rule.default_retention, null) != null
  }

  bucket                = aws_s3_bucket.s3_bucket[each.key].id
  expected_bucket_owner = var.expected_bucket_owner
  token                 = try(var.object_lock_configuration.token, null)

  rule {
    default_retention {
      mode  = var.object_lock_configuration.rule.default_retention.mode
      days  = try(var.object_lock_configuration.rule.default_retention.days, null)
      years = try(var.object_lock_configuration.rule.default_retention.years, null)
    }
  }
}
