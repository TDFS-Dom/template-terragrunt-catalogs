locals {
  # Support both new queues map and legacy single queue variables
  all_queues = var.name != null ? {
    default = {
      name                        = var.name
      delay_seconds              = var.delay_seconds
      max_message_size           = var.max_message_size
      message_retention_seconds  = var.message_retention_seconds
      receive_wait_time_seconds  = var.receive_wait_time_seconds
      redrive_policy             = var.redrive_policy
      redrive_allow_policy       = var.redrive_allow_policy
      fifo_queue                 = var.fifo_queue
      content_based_deduplication = var.content_based_deduplication
      deduplication_scope        = var.deduplication_scope
      fifo_throughput_limit      = var.fifo_throughput_limit
      kms_master_key_id          = var.kms_master_key_id
      kms_data_key_reuse_period_seconds = var.kms_data_key_reuse_period_seconds
      sqs_managed_sse_enabled    = var.sqs_managed_sse_enabled
      policy                     = var.policy
      visibility_timeout_seconds = var.visibility_timeout_seconds
      dead_letter_queue          = var.dead_letter_queue
      tags                       = var.tags
      allow_sns_topics           = var.allow_sns_topics
    }
  } : var.queues

  # Generate SNS access policies for each queue
  queue_policies = {
    for queue_key, queue_config in local.all_queues : queue_key => length(queue_config.allow_sns_topics) > 0 ? jsonencode({
      Version = "2012-10-17"
      Id = "__default_policy_ID"
      Statement = [
        {
          Sid    = "__owner_statement"
          Effect = "Allow"
          Principal = {
            AWS = "arn:aws:iam::${var.account_id}:root"
          }
          Action   = "SQS:*"
          Resource = "arn:aws:sqs:${var.aws_region}:${var.account_id}:${queue_config.name}"
        },
        {
          Sid    = "AllowSNSPublish"
          Effect = "Allow"
          Principal = {
            Service = "sns.amazonaws.com"
          }
          Action   = "SQS:SendMessage"
          Resource = "arn:aws:sqs:${var.aws_region}:${var.account_id}:${queue_config.name}"
          Condition = {
            ArnLike = {
              "aws:SourceArn" = queue_config.allow_sns_topics
            }
          }
        }
      ]
    }) : (queue_config.policy != null ? queue_config.policy : "")
  }
}

# Create dead letter queues first (only for object configurations)
resource "aws_sqs_queue" "dead_letter_queues" {
  for_each = {
    for queue_key, queue_config in local.all_queues : queue_key => queue_config
    if queue_config.dead_letter_queue != null && can(queue_config.dead_letter_queue.name)
  }

  name                       = each.value.dead_letter_queue.name
  delay_seconds              = try(each.value.dead_letter_queue.delay_seconds, 0)
  max_message_size           = try(each.value.dead_letter_queue.max_message_size, 262144)
  message_retention_seconds  = try(each.value.dead_letter_queue.message_retention_seconds, 1209600)
  receive_wait_time_seconds  = try(each.value.dead_letter_queue.receive_wait_time_seconds, 0)
  fifo_queue                 = each.value.fifo_queue
  content_based_deduplication = each.value.fifo_queue ? each.value.content_based_deduplication : false
  deduplication_scope        = each.value.deduplication_scope
  fifo_throughput_limit      = each.value.fifo_throughput_limit
  kms_master_key_id          = try(each.value.dead_letter_queue.kms_master_key_id, null)
  kms_data_key_reuse_period_seconds = try(each.value.dead_letter_queue.kms_data_key_reuse_period_seconds, 300)
  sqs_managed_sse_enabled    = try(each.value.dead_letter_queue.sqs_managed_sse_enabled, false)
  policy                     = try(each.value.dead_letter_queue.policy, null)
  visibility_timeout_seconds = try(each.value.dead_letter_queue.visibility_timeout_seconds, 30)

  tags = merge(var.tags, each.value.tags)
}

# Create main queues
resource "aws_sqs_queue" "queues" {
  for_each = local.all_queues

  name                       = each.value.name
  delay_seconds              = each.value.delay_seconds
  max_message_size           = each.value.max_message_size
  message_retention_seconds  = each.value.message_retention_seconds
  receive_wait_time_seconds  = each.value.receive_wait_time_seconds
  redrive_policy = each.value.dead_letter_queue != null ? (
    can(each.value.dead_letter_queue.name) ? jsonencode({
      deadLetterTargetArn = aws_sqs_queue.dead_letter_queues[each.key].arn
      maxReceiveCount     = each.value.dead_letter_queue.max_receive_count
    }) : jsonencode({
      deadLetterTargetArn = "arn:aws:sqs:${var.aws_region}:${var.account_id}:${each.value.dead_letter_queue}"
      maxReceiveCount     = 3
    })
  ) : each.value.redrive_policy
  redrive_allow_policy       = each.value.redrive_allow_policy
  fifo_queue                 = each.value.fifo_queue
  content_based_deduplication = each.value.content_based_deduplication
  deduplication_scope        = each.value.deduplication_scope
  fifo_throughput_limit      = each.value.fifo_throughput_limit
  kms_master_key_id          = each.value.kms_master_key_id
  kms_data_key_reuse_period_seconds = each.value.kms_data_key_reuse_period_seconds
  sqs_managed_sse_enabled    = each.value.sqs_managed_sse_enabled
  visibility_timeout_seconds = each.value.visibility_timeout_seconds

  tags = merge(var.tags, each.value.tags)
}

# Set queue policies separately (only when needed)
resource "aws_sqs_queue_policy" "queue_policies" {
  for_each = {
    for queue_key, policy in local.queue_policies : queue_key => policy
    if policy != ""
  }

  queue_url = aws_sqs_queue.queues[each.key].id
  policy    = each.value
}

# Legacy outputs for backward compatibility
resource "aws_sqs_queue" "this" {
  count = var.name != null ? 1 : 0

  name                       = var.name
  delay_seconds              = var.delay_seconds
  max_message_size           = var.max_message_size
  message_retention_seconds  = var.message_retention_seconds
  receive_wait_time_seconds  = var.receive_wait_time_seconds
  redrive_policy = var.dead_letter_queue != null ? (
    can(var.dead_letter_queue.name) ? jsonencode({
      deadLetterTargetArn = aws_sqs_queue.dead_letter_queue[0].arn
      maxReceiveCount     = var.dead_letter_queue.max_receive_count
    }) : jsonencode({
      deadLetterTargetArn = "arn:aws:sqs:${var.aws_region}:${var.account_id}:${var.dead_letter_queue}"
      maxReceiveCount     = 3
    })
  ) : var.redrive_policy
  redrive_allow_policy       = var.redrive_allow_policy
  fifo_queue                 = var.fifo_queue
  content_based_deduplication = var.content_based_deduplication
  deduplication_scope        = var.deduplication_scope
  fifo_throughput_limit      = var.fifo_throughput_limit
  kms_master_key_id          = var.kms_master_key_id
  kms_data_key_reuse_period_seconds = var.kms_data_key_reuse_period_seconds
  sqs_managed_sse_enabled    = var.sqs_managed_sse_enabled
  visibility_timeout_seconds = var.visibility_timeout_seconds

  tags = var.tags
}

# Legacy queue policy (only when needed)
resource "aws_sqs_queue_policy" "this" {
  count = var.name != null && var.policy != null && var.policy != "" ? 1 : 0

  queue_url = aws_sqs_queue.this[0].id
  policy    = var.policy
}

resource "aws_sqs_queue" "dead_letter_queue" {
  count = var.name != null && var.dead_letter_queue != null && can(var.dead_letter_queue.name) ? 1 : 0

  name                       = var.dead_letter_queue.name
  delay_seconds              = try(var.dead_letter_queue.delay_seconds, 0)
  max_message_size           = try(var.dead_letter_queue.max_message_size, 262144)
  message_retention_seconds  = try(var.dead_letter_queue.message_retention_seconds, 1209600)
  receive_wait_time_seconds  = try(var.dead_letter_queue.receive_wait_time_seconds, 0)
  fifo_queue                 = var.fifo_queue
  content_based_deduplication = var.fifo_queue ? var.content_based_deduplication : false
  deduplication_scope        = var.deduplication_scope
  fifo_throughput_limit      = var.fifo_throughput_limit
  kms_master_key_id          = try(var.dead_letter_queue.kms_master_key_id, null)
  kms_data_key_reuse_period_seconds = try(var.dead_letter_queue.kms_data_key_reuse_period_seconds, 300)
  sqs_managed_sse_enabled    = try(var.dead_letter_queue.sqs_managed_sse_enabled, false)
  policy                     = try(var.dead_letter_queue.policy, null)
  visibility_timeout_seconds = try(var.dead_letter_queue.visibility_timeout_seconds, 30)

  tags = var.tags
}