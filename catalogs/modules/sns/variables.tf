variable "topics" {
  description = "Map of SNS topics to create"
  type = map(object({
    name                        = string
    display_name               = optional(string, null)
    policy                     = optional(string, null)
    delivery_policy            = optional(string, null)
    application_success_feedback_role_arn = optional(string, null)
    application_success_feedback_sample_rate = optional(number, null)
    application_failure_feedback_role_arn = optional(string, null)
    http_success_feedback_role_arn = optional(string, null)
    http_success_feedback_sample_rate = optional(number, null)
    http_failure_feedback_role_arn = optional(string, null)
    lambda_success_feedback_role_arn = optional(string, null)
    lambda_success_feedback_sample_rate = optional(number, null)
    lambda_failure_feedback_role_arn = optional(string, null)
    sqs_success_feedback_role_arn = optional(string, null)
    sqs_success_feedback_sample_rate = optional(number, null)
    sqs_failure_feedback_role_arn = optional(string, null)
    fifo_topic                 = optional(bool, false)
    content_based_deduplication = optional(bool, false)
    kms_master_key_id          = optional(string, null)
    signature_version          = optional(number, null)
    tracing_config             = optional(string, null)
    subscriptions = optional(list(object({
      protocol             = string
      endpoint             = string
      endpoint_auto_confirms = optional(bool, false)
      confirmation_timeout_in_minutes = optional(number, 1)
      filter_policy        = optional(string, null)
      filter_policy_scope  = optional(string, null)
      raw_message_delivery = optional(bool, false)
      delivery_policy      = optional(string, null)
      redrive_policy       = optional(string, null)
      subscription_role_arn = optional(string, null)
    })), [])
    tags                       = optional(map(string), {})
    # Auto-policy generation for SQS access
    allow_sqs_queues          = optional(list(string), [])
  }))
  default = {}
}

# Legacy single topic support for backward compatibility
variable "name" {
  description = "Name of the SNS topic (legacy - use topics instead)"
  type        = string
  default     = null
}

variable "display_name" {
  description = "Display name for the SNS topic"
  type        = string
  default     = null
}

variable "policy" {
  description = "The JSON policy for the SNS topic"
  type        = string
  default     = null
}

variable "delivery_policy" {
  description = "The JSON delivery policy for the SNS topic"
  type        = string
  default     = null
}

variable "application_success_feedback_role_arn" {
  description = "IAM role ARN for application success feedback"
  type        = string
  default     = null
}

variable "application_success_feedback_sample_rate" {
  description = "Sample rate for application success feedback"
  type        = number
  default     = null
}

variable "application_failure_feedback_role_arn" {
  description = "IAM role ARN for application failure feedback"
  type        = string
  default     = null
}

variable "http_success_feedback_role_arn" {
  description = "IAM role ARN for HTTP success feedback"
  type        = string
  default     = null
}

variable "http_success_feedback_sample_rate" {
  description = "Sample rate for HTTP success feedback"
  type        = number
  default     = null
}

variable "http_failure_feedback_role_arn" {
  description = "IAM role ARN for HTTP failure feedback"
  type        = string
  default     = null
}

variable "lambda_success_feedback_role_arn" {
  description = "IAM role ARN for Lambda success feedback"
  type        = string
  default     = null
}

variable "lambda_success_feedback_sample_rate" {
  description = "Sample rate for Lambda success feedback"
  type        = number
  default     = null
}

variable "lambda_failure_feedback_role_arn" {
  description = "IAM role ARN for Lambda failure feedback"
  type        = string
  default     = null
}

variable "sqs_success_feedback_role_arn" {
  description = "IAM role ARN for SQS success feedback"
  type        = string
  default     = null
}

variable "sqs_success_feedback_sample_rate" {
  description = "Sample rate for SQS success feedback"
  type        = number
  default     = null
}

variable "sqs_failure_feedback_role_arn" {
  description = "IAM role ARN for SQS failure feedback"
  type        = string
  default     = null
}

variable "fifo_topic" {
  description = "Whether the topic is FIFO"
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Whether to enable content-based deduplication for FIFO topics"
  type        = bool
  default     = false
}

variable "kms_master_key_id" {
  description = "KMS key ID for encryption"
  type        = string
  default     = null
}

variable "signature_version" {
  description = "Signature version for the topic"
  type        = number
  default     = null
}

variable "tracing_config" {
  description = "Tracing configuration for the topic"
  type        = string
  default     = null
}

variable "subscriptions" {
  description = "List of subscriptions for the SNS topic"
  type = list(object({
    protocol             = string
    endpoint             = string
    endpoint_auto_confirms = optional(bool, false)
    confirmation_timeout_in_minutes = optional(number, 1)
    filter_policy        = optional(string, null)
    filter_policy_scope  = optional(string, null)
    raw_message_delivery = optional(bool, false)
    delivery_policy      = optional(string, null)
    redrive_policy       = optional(string, null)
    subscription_role_arn = optional(string, null)
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to the SNS topic"
  type        = map(string)
  default     = {}
}

# Legacy variables for auto-policy generation
variable "allow_sqs_queues" {
  description = "List of SQS queue ARNs that this topic can send messages to (legacy - use topics.allow_sqs_queues instead)"
  type        = list(string)
  default     = []
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}
