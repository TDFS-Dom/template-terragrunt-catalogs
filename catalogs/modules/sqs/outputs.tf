# Multi-queue outputs
output "queues" {
  description = "Map of SQS queue information"
  value = {
    for queue_key, queue in aws_sqs_queue.queues : queue_key => {
      arn  = queue.arn
      id   = queue.id
      name = queue.name
      url  = queue.url
    }
  }
}

output "dead_letter_queues" {
  description = "Map of dead letter queue information"
  value = {
    for queue_key, queue in aws_sqs_queue.dead_letter_queues : queue_key => {
      arn  = queue.arn
      id   = queue.id
      name = queue.name
      url  = queue.url
    }
  }
}

# Legacy single queue outputs for backward compatibility
output "queue_arn" {
  description = "ARN of the SQS queue (legacy - use queues output)"
  value       = var.name != null ? aws_sqs_queue.this[0].arn : null
}

output "queue_id" {
  description = "ID of the SQS queue (legacy - use queues output)"
  value       = var.name != null ? aws_sqs_queue.this[0].id : null
}

output "queue_name" {
  description = "Name of the SQS queue (legacy - use queues output)"
  value       = var.name != null ? aws_sqs_queue.this[0].name : null
}

output "queue_url" {
  description = "URL of the SQS queue (legacy - use queues output)"
  value       = var.name != null ? aws_sqs_queue.this[0].url : null
}

output "dead_letter_queue_arn" {
  description = "ARN of the dead letter queue (legacy - use dead_letter_queues output)"
  value       = var.name != null && var.dead_letter_queue != null ? aws_sqs_queue.dead_letter_queue[0].arn : null
}

output "dead_letter_queue_id" {
  description = "ID of the dead letter queue (legacy - use dead_letter_queues output)"
  value       = var.name != null && var.dead_letter_queue != null ? aws_sqs_queue.dead_letter_queue[0].id : null
}

output "dead_letter_queue_name" {
  description = "Name of the dead letter queue (legacy - use dead_letter_queues output)"
  value       = var.name != null && var.dead_letter_queue != null ? aws_sqs_queue.dead_letter_queue[0].name : null
}

output "dead_letter_queue_url" {
  description = "URL of the dead letter queue (legacy - use dead_letter_queues output)"
  value       = var.name != null && var.dead_letter_queue != null ? aws_sqs_queue.dead_letter_queue[0].url : null
}