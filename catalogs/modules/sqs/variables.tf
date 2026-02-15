variable "queues" {
  description = "Map of SQS queues to create"
  type = map(object({
    name                        = string
    delay_seconds              = optional(number, 0)
    max_message_size           = optional(number, 262144)
    message_retention_seconds  = optional(number, 345600)
    receive_wait_time_seconds  = optional(number, 0)
    redrive_policy             = optional(string, null)
    redrive_allow_policy       = optional(string, null)
    fifo_queue                 = optional(bool, false)
    content_based_deduplication = optional(bool, false)
    deduplication_scope        = optional(string, null)
    fifo_throughput_limit      = optional(string, null)
    kms_master_key_id          = optional(string, null)
    kms_data_key_reuse_period_seconds = optional(number, 300)
    sqs_managed_sse_enabled    = optional(bool, false)
    policy                     = optional(string, null)
    visibility_timeout_seconds = optional(number, 30)
    dead_letter_queue          = optional(any, null)
    tags                       = optional(map(string), {})
    # Auto-policy generation for SNS access
    allow_sns_topics          = optional(list(string), [])
  }))
  default = {}
}

# Legacy single queue support for backward compatibility
variable "name" {
  description = "Name of the SQS queue (legacy - use queues instead)"
  type        = string
  default     = null
}

variable "delay_seconds" {
  description = "The time in seconds that the delivery of all messages in the queue will be delayed"
  type        = number
  default     = 0
}

variable "max_message_size" {
  description = "The limit of how many bytes a message can contain before Amazon SQS rejects it"
  type        = number
  default     = 262144
}

variable "message_retention_seconds" {
  description = "The number of seconds Amazon SQS retains a message"
  type        = number
  default     = 345600
}

variable "receive_wait_time_seconds" {
  description = "The time for which a ReceiveMessage call will wait for a message to arrive"
  type        = number
  default     = 0
}

variable "redrive_policy" {
  description = "The JSON policy to set up the Dead Letter Queue"
  type        = string
  default     = null
}

variable "redrive_allow_policy" {
  description = "The JSON policy to set up the Dead Letter Queue redrive permission"
  type        = string
  default     = null
}

variable "fifo_queue" {
  description = "Whether the queue is FIFO"
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Whether to enable content-based deduplication for FIFO queues"
  type        = bool
  default     = false
}

variable "deduplication_scope" {
  description = "Specifies whether message deduplication occurs at the message group or queue level"
  type        = string
  default     = null
}

variable "fifo_throughput_limit" {
  description = "Specifies whether the FIFO queue throughput quota applies to the entire queue or per message group"
  type        = string
  default     = null
}

variable "kms_master_key_id" {
  description = "The ID of an AWS-managed customer master key (CMK) for Amazon SQS"
  type        = string
  default     = null
}

variable "kms_data_key_reuse_period_seconds" {
  description = "The length of time, in seconds, for which Amazon SQS can reuse a data key"
  type        = number
  default     = 300
}

variable "sqs_managed_sse_enabled" {
  description = "Whether to enable server-side encryption using SQS owned encryption keys"
  type        = bool
  default     = false
}

variable "policy" {
  description = "The JSON policy for the SQS queue"
  type        = string
  default     = null
}

variable "visibility_timeout_seconds" {
  description = "The visibility timeout for the queue"
  type        = number
  default     = 30
}

variable "dead_letter_queue" {
  description = "Configuration for dead letter queue (can be object for creating new DLQ or string for referencing existing DLQ)"
  type = any
  default = null
}

variable "tags" {
  description = "Tags to apply to the SQS queue"
  type        = map(string)
  default     = {}
}

# Required variables for resource ARN construction
variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "aws_region" {
  description = "AWS Region"
  type        = string
}

# Legacy variables for auto-policy generation
variable "allow_sns_topics" {
  description = "List of SNS topic ARNs that can send messages to this queue (legacy - use queues.allow_sns_topics instead)"
  type        = list(string)
  default     = []
}