locals {
  # Support both new topics map and legacy single topic variables
  all_topics = var.name != null ? {
    default = {
      name                        = var.name
      display_name               = var.display_name
      policy                     = var.policy
      delivery_policy            = var.delivery_policy
      application_success_feedback_role_arn = var.application_success_feedback_role_arn
      application_success_feedback_sample_rate = var.application_success_feedback_sample_rate
      application_failure_feedback_role_arn = var.application_failure_feedback_role_arn
      http_success_feedback_role_arn = var.http_success_feedback_role_arn
      http_success_feedback_sample_rate = var.http_success_feedback_sample_rate
      http_failure_feedback_role_arn = var.http_failure_feedback_role_arn
      lambda_success_feedback_role_arn = var.lambda_success_feedback_role_arn
      lambda_success_feedback_sample_rate = var.lambda_success_feedback_sample_rate
      lambda_failure_feedback_role_arn = var.lambda_failure_feedback_role_arn
      sqs_success_feedback_role_arn = var.sqs_success_feedback_role_arn
      sqs_success_feedback_sample_rate = var.sqs_success_feedback_sample_rate
      sqs_failure_feedback_role_arn = var.sqs_failure_feedback_role_arn
      fifo_topic                 = var.fifo_topic
      content_based_deduplication = var.content_based_deduplication
      kms_master_key_id          = var.kms_master_key_id
      signature_version          = var.signature_version
      tracing_config             = var.tracing_config
      subscriptions              = var.subscriptions
      tags                       = var.tags
      allow_sqs_queues           = var.allow_sqs_queues
    }
  } : var.topics

  # Generate SQS access policies for each topic
  topic_policies = {
    for topic_key, topic_config in local.all_topics : topic_key => length(topic_config.allow_sqs_queues) > 0 ? jsonencode({
      Version = "2008-10-17"
      Id = "__default_policy_ID"
      Statement = [
        {
          Sid    = "__default_statement_ID"
          Effect = "Allow"
          Principal = {
            AWS = "*"
          }
          Action = [
            "SNS:Publish",
            "SNS:RemovePermission",
            "SNS:SetTopicAttributes",
            "SNS:DeleteTopic",
            "SNS:ListSubscriptionsByTopic",
            "SNS:GetTopicAttributes",
            "SNS:AddPermission",
            "SNS:Subscribe"
          ]
          Resource = "arn:aws:sns:${var.aws_region}:${var.account_id}:${topic_config.name}"
          Condition = {
            StringEquals = {
              "AWS:SourceAccount" = var.account_id
            }
          }
        }
      ]
    }) : (topic_config.policy != null ? topic_config.policy : "")
  }

  # Flatten subscriptions for all topics
  topic_subscriptions = flatten([
    for topic_key, topic_config in local.all_topics : [
      for sub_idx, subscription in topic_config.subscriptions : {
        topic_key        = topic_key
        subscription_key = "${topic_key}-${sub_idx}"
        topic_arn        = aws_sns_topic.topics[topic_key].arn
        protocol                        = subscription.protocol
        endpoint                        = subscription.endpoint
        endpoint_auto_confirms          = subscription.endpoint_auto_confirms
        confirmation_timeout_in_minutes = subscription.confirmation_timeout_in_minutes
        filter_policy                   = subscription.filter_policy
        filter_policy_scope             = subscription.filter_policy_scope
        raw_message_delivery            = subscription.raw_message_delivery
        delivery_policy                 = subscription.delivery_policy
        redrive_policy                  = subscription.redrive_policy
        subscription_role_arn           = subscription.subscription_role_arn
      }
    ]
  ])
}

# Create multiple topics
resource "aws_sns_topic" "topics" {
  for_each = local.all_topics

  name                              = each.value.name
  display_name                      = each.value.display_name
  delivery_policy                   = each.value.delivery_policy
  application_success_feedback_role_arn = each.value.application_success_feedback_role_arn
  application_success_feedback_sample_rate = each.value.application_success_feedback_sample_rate
  application_failure_feedback_role_arn = each.value.application_failure_feedback_role_arn
  http_success_feedback_role_arn    = each.value.http_success_feedback_role_arn
  http_success_feedback_sample_rate = each.value.http_success_feedback_sample_rate
  http_failure_feedback_role_arn    = each.value.http_failure_feedback_role_arn
  lambda_success_feedback_role_arn  = each.value.lambda_success_feedback_role_arn
  lambda_success_feedback_sample_rate = each.value.lambda_success_feedback_sample_rate
  lambda_failure_feedback_role_arn  = each.value.lambda_failure_feedback_role_arn
  sqs_success_feedback_role_arn     = each.value.sqs_success_feedback_role_arn
  sqs_success_feedback_sample_rate  = each.value.sqs_success_feedback_sample_rate
  sqs_failure_feedback_role_arn     = each.value.sqs_failure_feedback_role_arn
  fifo_topic                        = each.value.fifo_topic
  content_based_deduplication       = each.value.content_based_deduplication
  kms_master_key_id                 = each.value.kms_master_key_id
  signature_version                 = each.value.signature_version
  tracing_config                    = each.value.tracing_config

  tags = merge(var.tags, each.value.tags)
}

# Set topic policies separately (only when needed)
resource "aws_sns_topic_policy" "topic_policies" {
  for_each = {
    for topic_key, policy in local.topic_policies : topic_key => policy
    if policy != ""
  }

  arn    = aws_sns_topic.topics[each.key].arn
  policy = each.value
}

# Create subscriptions for all topics
resource "aws_sns_topic_subscription" "subscriptions" {
  for_each = {
    for sub in local.topic_subscriptions : sub.subscription_key => sub
  }

  topic_arn                       = each.value.topic_arn
  protocol                        = each.value.protocol
  endpoint                        = each.value.endpoint
  endpoint_auto_confirms          = each.value.endpoint_auto_confirms
  confirmation_timeout_in_minutes = each.value.confirmation_timeout_in_minutes
  filter_policy                   = each.value.filter_policy
  filter_policy_scope             = each.value.filter_policy_scope
  raw_message_delivery            = each.value.raw_message_delivery
  delivery_policy                 = each.value.delivery_policy
  redrive_policy                  = each.value.redrive_policy
  subscription_role_arn           = each.value.subscription_role_arn
}

# Legacy single topic support for backward compatibility
resource "aws_sns_topic" "this" {
  count = var.name != null ? 1 : 0

  name                              = var.name
  display_name                      = var.display_name
  policy                            = var.policy
  delivery_policy                   = var.delivery_policy
  application_success_feedback_role_arn = var.application_success_feedback_role_arn
  application_success_feedback_sample_rate = var.application_success_feedback_sample_rate
  application_failure_feedback_role_arn = var.application_failure_feedback_role_arn
  http_success_feedback_role_arn    = var.http_success_feedback_role_arn
  http_success_feedback_sample_rate = var.http_success_feedback_sample_rate
  http_failure_feedback_role_arn    = var.http_failure_feedback_role_arn
  lambda_success_feedback_role_arn  = var.lambda_success_feedback_role_arn
  lambda_success_feedback_sample_rate = var.lambda_success_feedback_sample_rate
  lambda_failure_feedback_role_arn  = var.lambda_failure_feedback_role_arn
  sqs_success_feedback_role_arn     = var.sqs_success_feedback_role_arn
  sqs_success_feedback_sample_rate  = var.sqs_success_feedback_sample_rate
  sqs_failure_feedback_role_arn     = var.sqs_failure_feedback_role_arn
  fifo_topic                        = var.fifo_topic
  content_based_deduplication       = var.content_based_deduplication
  kms_master_key_id                 = var.kms_master_key_id
  signature_version                 = var.signature_version
  tracing_config                    = var.tracing_config

  tags = var.tags
}

resource "aws_sns_topic_subscription" "this" {
  for_each = var.name != null ? {
    for idx, subscription in var.subscriptions : idx => subscription
  } : {}

  topic_arn                       = aws_sns_topic.this[0].arn
  protocol                        = each.value.protocol
  endpoint                        = each.value.endpoint
  endpoint_auto_confirms          = each.value.endpoint_auto_confirms
  confirmation_timeout_in_minutes = each.value.confirmation_timeout_in_minutes
  filter_policy                   = each.value.filter_policy
  filter_policy_scope             = each.value.filter_policy_scope
  raw_message_delivery            = each.value.raw_message_delivery
  delivery_policy                 = each.value.delivery_policy
  redrive_policy                  = each.value.redrive_policy
  subscription_role_arn           = each.value.subscription_role_arn
}