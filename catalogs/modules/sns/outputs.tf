# Multi-topic outputs
output "topics" {
  description = "Map of SNS topic information"
  value = {
    for topic_key, topic in aws_sns_topic.topics : topic_key => {
      arn                      = topic.arn
      name                     = topic.name
      id                       = topic.id
      owner                    = topic.owner
      beginning_archive_time   = topic.beginning_archive_time
    }
  }
}

output "topic_subscriptions" {
  description = "Map of topic subscription information"
  value = {
    for sub_key, subscription in aws_sns_topic_subscription.subscriptions : sub_key => {
      arn                   = subscription.arn
      confirmation_was_authenticated = subscription.confirmation_was_authenticated
      owner_id              = subscription.owner_id
      pending_confirmation  = subscription.pending_confirmation
    }
  }
}

# Legacy single topic outputs for backward compatibility
output "topic_arn" {
  description = "ARN of the SNS topic (legacy - use topics output)"
  value       = var.name != null ? aws_sns_topic.this[0].arn : null
}

output "topic_name" {
  description = "Name of the SNS topic (legacy - use topics output)"
  value       = var.name != null ? aws_sns_topic.this[0].name : null
}

output "topic_id" {
  description = "ID of the SNS topic (legacy - use topics output)"
  value       = var.name != null ? aws_sns_topic.this[0].id : null
}

output "topic_owner" {
  description = "AWS account ID of the topic owner (legacy - use topics output)"
  value       = var.name != null ? aws_sns_topic.this[0].owner : null
}

output "topic_beginning_archive_time" {
  description = "The oldest timestamp at which a FIFO topic subscriber can start a replay (legacy - use topics output)"
  value       = var.name != null ? aws_sns_topic.this[0].beginning_archive_time : null
}

output "subscriptions" {
  description = "Map of subscription information (legacy - use topic_subscriptions output)"
  value = {
    for idx, subscription in aws_sns_topic_subscription.this : idx => {
      arn                   = subscription.arn
      confirmation_was_authenticated = subscription.confirmation_was_authenticated
      owner_id              = subscription.owner_id
      pending_confirmation  = subscription.pending_confirmation
    }
  }
}