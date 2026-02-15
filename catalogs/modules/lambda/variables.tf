# Core Lambda Configuration
variable "create_function" {
  description = "Whether to create the Lambda function"
  type        = bool
  default     = true
}

variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "function_name_override" {
  description = "Override the full function name (ignores name_prefix)"
  type        = string
  default     = null
}

variable "name_prefix" {
  description = "Prefix to add to function name"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the Lambda function"
  type        = string
  default     = null
}

# Code Configuration
variable "package_type" {
  description = "Lambda deployment package type. Valid values are Zip and Image"
  type        = string
  default     = "Zip"
  
  validation {
    condition     = contains(["Zip", "Image"], var.package_type)
    error_message = "package_type must be either 'Zip' or 'Image'."
  }
}

variable "filename" {
  description = "Path to the function's deployment package within the local filesystem (for Zip packages)"
  type        = string
  default     = null
}

variable "s3_bucket" {
  description = "S3 bucket location containing the function's deployment package (for Zip packages)"
  type        = string
  default     = null
}

variable "s3_key" {
  description = "S3 key of an object containing the function's deployment package (for Zip packages)"
  type        = string
  default     = null
}

variable "s3_object_version" {
  description = "Object version containing the function's deployment package (for Zip packages)"
  type        = string
  default     = null
}

variable "image_uri" {
  description = "ECR image URI containing the function's deployment package (for Image packages)"
  type        = string
  default     = null
}

variable "source_code_hash" {
  description = "Virtual attribute used to trigger updates"
  type        = string
  default     = null
}

# Runtime Configuration
variable "runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.9"
}

variable "handler" {
  description = "Function entrypoint in your code"
  type        = string
  default     = "index.handler"
}

variable "timeout" {
  description = "Amount of time your Lambda Function has to run in seconds"
  type        = number
  default     = 3
}

variable "memory_size" {
  description = "Amount of memory in MB your Lambda Function can use at runtime"
  type        = number
  default     = 128
}

variable "architectures" {
  description = "Instruction set architecture for your Lambda function"
  type        = list(string)
  default     = ["x86_64"]
}

variable "layers" {
  description = "List of Lambda Layer Version ARNs (maximum of 5) to attach to your Lambda Function"
  type        = list(string)
  default     = []
}

variable "reserved_concurrent_executions" {
  description = "Amount of reserved concurrent executions for this lambda function"
  type        = number
  default     = -1
}

variable "publish" {
  description = "Whether to publish creation/change as new Lambda Function Version"
  type        = bool
  default     = false
}

# Environment Configuration
variable "environment_variables" {
  description = "Map of environment variables that are accessible from the function code during execution"
  type        = map(string)
  default     = null
}

# VPC Configuration
variable "vpc_subnet_ids" {
  description = "List of subnet IDs associated with the Lambda function"
  type        = list(string)
  default     = null
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs associated with the Lambda function"
  type        = list(string)
  default     = null
}

# IAM Configuration
variable "create_role" {
  description = "Whether to create IAM role for Lambda function"
  type        = bool
  default     = true
}

variable "lambda_role_arn" {
  description = "IAM role ARN attached to the Lambda Function (required if create_role is false)"
  type        = string
  default     = null
}

variable "additional_policy_arns" {
  description = "List of additional policy ARNs to attach to the Lambda execution role"
  type        = list(string)
  default     = []
}

variable "custom_policy" {
  description = "Custom IAM policy document to attach to the Lambda execution role"
  type        = string
  default     = null
}

# CloudWatch Logs Configuration
variable "create_log_group" {
  description = "Whether to create CloudWatch log group for Lambda function"
  type        = bool
  default     = true
}

variable "log_retention_in_days" {
  description = "Specifies the number of days you want to retain log events in the specified log group"
  type        = number
  default     = 14
}

variable "log_kms_key_id" {
  description = "KMS Key ID for encrypting CloudWatch logs"
  type        = string
  default     = null
}

# Security Configuration
variable "kms_key_arn" {
  description = "Amazon Resource Name (ARN) of the AWS Key Management Service (KMS) key that's used to encrypt your function's environment variables"
  type        = string
  default     = null
}

variable "dead_letter_target_arn" {
  description = "ARN of the dead letter queue or topic"
  type        = string
  default     = null
}

# Tracing Configuration
variable "tracing_mode" {
  description = "Tracing mode of the Lambda function. Valid values are PassThrough and Active"
  type        = string
  default     = null
  
  validation {
    condition     = var.tracing_mode == null || contains(["PassThrough", "Active"], var.tracing_mode)
    error_message = "tracing_mode must be either 'PassThrough' or 'Active'."
  }
}

# Image Configuration (for container images)
variable "image_config" {
  description = "Configuration block for the Lambda function's container image"
  type = object({
    command           = optional(list(string))
    entry_point       = optional(list(string))
    working_directory = optional(string)
  })
  default = null
}

# Lambda Permissions
variable "allow_api_gateway_invoke" {
  description = "Allow API Gateway to invoke the Lambda function"
  type        = bool
  default     = false
}

variable "api_gateway_source_arn" {
  description = "Source ARN for API Gateway permissions"
  type        = string
  default     = null
}

variable "allow_s3_invoke" {
  description = "Allow S3 to invoke the Lambda function"
  type        = bool
  default     = false
}

variable "s3_source_arn" {
  description = "Source ARN for S3 permissions"
  type        = string
  default     = null
}

variable "allow_cloudwatch_events_invoke" {
  description = "Allow CloudWatch Events to invoke the Lambda function"
  type        = bool
  default     = false
}

variable "cloudwatch_events_source_arn" {
  description = "Source ARN for CloudWatch Events permissions"
  type        = string
  default     = null
}

# Lambda Alias Configuration
variable "create_alias" {
  description = "Whether to create a Lambda alias"
  type        = bool
  default     = false
}

variable "alias_name" {
  description = "Name for the alias"
  type        = string
  default     = "live"
}

variable "alias_description" {
  description = "Description of the alias"
  type        = string
  default     = null
}

variable "alias_function_version" {
  description = "Lambda function version for which you are creating the alias"
  type        = string
  default     = null
}

variable "alias_routing_additional_version_weights" {
  description = "Map of additional version weights for alias routing"
  type        = map(number)
  default     = null
}

# Tags
variable "tags" {
  description = "Map of tags to assign to resources"
  type        = map(string)
  default     = {}
}

variable "function_tags" {
  description = "Map of tags to assign specifically to the Lambda function"
  type        = map(string)
  default     = {}
}