################################################################################
# S3 Variables
################################################################################
variable "create_s3" {
  type        = bool
  default     = true
  description = "A boolean flag to determine whether to create S3 bucket"
  validation {
    condition     = contains([true, false], var.create_s3)
    error_message = "Valid values for variable: create_s3 are `true`, `false`."
  }
}

variable "enable_replication" {
  type        = bool
  default     = false
  description = "A boolean flag to determine whether to enable S3 bucket replication"
  validation {
    condition     = contains([true, false], var.enable_replication)
    error_message = "Valid values for variable: create_s3 are `true`, `false`."
  }
}

variable "s3_bucket_name" {
  description = "The name of the S3 bucket (deprecated - use s3_buckets for multiple buckets)"
  type        = string
  default     = ""
}

variable "s3_buckets" {
  description = "Map of S3 bucket configurations. Key is bucket identifier, value contains bucket settings."
  type        = any
  default     = {}
}

variable "s3_kms_key_arn" {
  description = "The ARN of the KMS CMK to use for encryption"
  default     = null
  type        = string
  validation {
    condition     = var.s3_kms_key_arn != null ? can(regex("^arn:aws:kms:([a-zA-Z0-9\\-])+:[[:digit:]]{12}:key/.+", var.s3_kms_key_arn)) : true
    error_message = "Valid values for variable: must be a valid AWS KMS ARN. (ex: arn:aws:kms:us-east-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab)"
  }
}

variable "s3_sse_algorithm" {
  type        = string
  description = "The server-side encryption algorithm to use"
  default     = "aws:kms"
  validation {
    condition     = contains(["AES256", "aws:kms"], var.s3_sse_algorithm)
    error_message = "Valid values for variable: s3_sse_algorithm are `AES256 `, `aws:kms`."
  }
}

variable "s3_lifecycle_rule" {
  description = "List of maps containing configuration of object lifecycle management."
  type        = any
  default     = []
}

variable "s3_expiration_rule" {
  description = "current object expiration rule"
  type = map(object({
    date                         = optional(string)
    days                         = optional(number)
    expired_object_delete_marker = optional(bool)
  }))

  default = {
    expiration_rule = {
      days = 90
      #expired_object_delete_marker = true
    }
  }
}

variable "s3_noncurrent_expiration_rule" {
  description = "noncurrent version expiration rule"
  type = map(object({
    newer_noncurrent_versions = optional(number)
    noncurrent_days           = optional(number)
  }))

  default = {
    noncurrent_expiration_rule = {
      noncurrent_days = 90
    }
  }
}

variable "s3_force_destroy" {
  default     = false
  type        = bool
  description = "A boolean that indicates all objects (including any locked objects) should be deleted from the bucket so that the bucket can be destroyed without error."
  validation {
    condition     = contains([true, false], var.s3_force_destroy)
    error_message = "Valid values for variable: s3_force_destroy are `true`, `false`."
  }
}

variable "s3_versioning" {
  description = "Provides a resource for controlling versioning on an S3 bucket. "
  type = object({
    status     = optional(bool, true)
    mfa        = optional(string, null)
    mfa_delete = optional(bool, false)
  })
  default = {}
}

variable "s3_expected_bucket_owner" {
  description = "The account ID of the expected bucket owner"
  type        = string
  default     = null
}

variable "s3_cors_rule" {
  description = "List of maps containing rules for Cross-Origin Resource Sharing."
  type        = any
  default     = []
}

variable "s3_server_access_logging" {
  type = object({
    target_bucket = string
    target_prefix = optional(string)
  })
  default     = null
  description = "Provides an S3 bucket (server access) logging resource. "
}

variable "s3_acl" {
  type        = string
  default     = null
  description = "ACL to apply to the S3 bucket"
  validation {
    condition     = var.s3_acl != null ? contains(["private", "public-read", "public-read-write", "aws-exec-read", "authenticated-read", "log-delivery-write"], var.s3_acl) : true
    error_message = "Valid values for variable: s3_acl are `private`, `public-read`, `public-read-write`, `aws-exec-read`, `authenticated-read`, `log-delivery-write`."
  }
}

variable "s3_policy" {
  type        = string
  default     = null
  description = "(Optional) A valid bucket policy JSON document. Note that if the policy document is not specific enough (but still valid), Terraform may view the policy as constantly changing in a terraform plan. In this case, please make sure you use the verbose/specific version of the policy. For more information about building AWS IAM policy documents with Terraform, see the AWS IAM Policy Document Guide."
}

variable "s3_attach_policy" {
  description = "Controls if S3 bucket should have bucket policy attached."
  type        = string
  default     = "deny-insecure"
  validation {
    condition     = contains(["deny-insecure", "elb-log"], var.s3_attach_policy)
    error_message = "Valid values for variable: s3_attach_policy are `deny-insecure`, `elb-log`."
  }
}

variable "s3_public_access_block" {
  default = {
    block_public_acls       = true
    block_public_policy     = true
    restrict_public_buckets = true
    ignore_public_acls      = true
  }
  description = "Manages S3 account-level Public Access Block configuration. For more information about these settings, see the AWS S3 Block Public Access documentation."
  type = object({
    block_public_acls       = optional(bool, true)
    block_public_policy     = optional(bool, true)
    restrict_public_buckets = optional(bool, true)
    ignore_public_acls      = optional(bool, true)
  })
}

variable "s3_tags" {
  description = "Additional tags for S3 bucket"
  type        = map(string)
  default     = {}
}

variable "s3_acl_grant" {
  description = "An ACL policy grant. Conflicts with `acl`"
  type        = any
  default     = []
}

variable "s3_control_object_ownership" {
  description = "Whether to manage S3 Bucket Ownership Controls on this bucket."
  type        = bool
  default     = true
  validation {
    condition     = contains([true, false], var.s3_control_object_ownership)
    error_message = "Valid values for variable: s3_control_object_ownership are `true`, `false`."
  }
}

variable "s3_object_ownership" {
  description = "Object ownership. Valid values: BucketOwnerPreferred, ObjectWriter or BucketOwnerEnforced"
  type        = string
  default     = "BucketOwnerPreferred"
  validation {
    condition     = contains(["BucketOwnerPreferred", "ObjectWriter", "BucketOwnerEnforced"], var.s3_object_ownership)
    error_message = "Valid values for variable: s3_object_ownership are `BucketOwnerPreferred`, `ObjectWriter`, `BucketOwnerEnforced`."
  }
}

variable "s3_object_lock_enabled" {
  description = "Whether S3 bucket should have an Object Lock configuration enabled."
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.s3_object_lock_enabled)
    error_message = "Valid values for variable: s3_object_lock_enabled are `true`, `false`."
  }
}

variable "s3_encrypted_uploads_only" {
  type        = bool
  default     = false
  description = "Set to `true` to prevent uploads of unencrypted objects to S3 bucket."
  validation {
    condition     = contains([true, false], var.s3_encrypted_uploads_only)
    error_message = "Valid values for variable: s3_encrypted_uploads_only are `true`, `false`."
  }
}

variable "s3_metric_configuration" {
  description = "Map containing bucket metric configuration."
  type        = any
  default     = []
}

variable "eventbridge" {
  description = "Whether to enable Amazon EventBridge notifications"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.eventbridge)
    error_message = "Valid values for variable: eventbridge are `true`, `false`."
  }
}

variable "lambda_notifications" {
  description = "Map of S3 bucket notifications to Lambda function"
  type        = any
  default     = {}
}

variable "sqs_notifications" {
  description = "Map of S3 bucket notifications to SQS queue"
  type        = any
  default     = {}
}

variable "sns_notifications" {
  description = "Map of S3 bucket notifications to SNS topic"
  type        = any
  default     = {}
}

## Replication variables
variable "create_replication_role" {
  type        = bool
  description = "Flag to decide if create replication role or not"
  default     = true
}

variable "replication_role_description" {
  description = "IAM Role description"
  type        = string
  default     = null
}

variable "replication_role_path" {
  description = "Path of IAM role"
  type        = string
  default     = "/"
}

variable "replication_role_max_session_duration" {
  description = "Maximum CLI/API session duration in seconds between 3600 and 43200"
  type        = number
  default     = 3600
  validation {
    condition     = var.replication_role_max_session_duration >= 3600 && var.replication_role_max_session_duration <= 43200
    error_message = "Valid values for variable: replication_role_max_session_duration must be between 3600 and 43200."
  }
}

variable "replication_role_force_detach_policies" {
  description = "Whether policies should be detached from this role when destroying"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.replication_role_force_detach_policies)
    error_message = "Valid values for variable: replication_role_force_detach_policies are `true`, `false`."
  }
}

variable "replication_role_permissions_boundary_arn" {
  description = "Permissions boundary ARN to use for IAM role"
  type        = string
  default     = null
}

variable "replication_role_additional_tags" {
  type        = map(string)
  description = "Additional tags for replication role"
  default     = {}
}

variable "replication_destination_bucket" {
  description = "Name of the destination bucket, required if you do not specify custom policy for replication IAM role"
  type        = string
  default     = ""
}

variable "replication_configuration" {
  description = "Map containing cross-region replication configuration."
  type        = any
  default     = {}
}

variable "replication_custom_policy_arn" {
  description = "additional policy attached to replication role"
  type        = string
  default     = null
}

variable "source_s3_bucket_arn" {
  description = "ARN of S3 bucket, in case create replication for existing bucket"
  type        = string
  default     = null
}

variable "replication_role_name_suffix" {
  description = "suffix added to replication role"
  type        = string
  default     = "s3-replication-role"
}

## S3 object lock configuration
variable "object_lock_configuration" {
  description = "Map containing S3 object locking configuration."
  type        = any
  default     = {}
}

variable "expected_bucket_owner" {
  description = "The account ID of the expected bucket owner"
  type        = string
  default     = null
}

## S3 object lock replication
variable "object_lock_replication_token" {
  description = "Token to allow replication to be enabled on an Object Lock-enabled bucket. You must contact AWS support for the bucket's Object Lock token."
  type        = string
  default     = null
}

################################################################################
# Common Variables
################################################################################

variable "no_prefix_postfix_bucket_name" {
  type        = bool
  description = "Decide whether using bucket name directly from variable or not. Be careful if you enable this flag, your bucket name could be possibly duplicated!"
  default     = false
}

variable "tags" {
  description = "A map of tags to add to all resources."
  type        = map(string)
  default     = {}
}

variable "master_prefix" {
  description = "To specify a key prefix for aws resource"
  type        = string
  default     = "dev"
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.master_prefix))
    error_message = "Valid values for variable: master_prefix cannot be empty."
  }
}

variable "aws_region" {
  description = "AWS Region name to deploy resources."
  type        = string
  default     = "ap-southeast-1"
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.aws_region))
    error_message = "Valid values for variable: must be valid AWS Region names. (ex: ap-southeast-1)"
  }
}

variable "assume_role" {
  description = "AssumeRole to manage the resources within account that owns"
  type        = string
  default     = null
  validation {
    condition     = var.assume_role != null ? can(regex("^arn:aws:iam::[[:digit:]]{12}:role/.+", var.assume_role)) : true
    error_message = "Valid values for variable: must be a valid AWS IAM role ARN. (ex: arn:aws:iam::111122223333:role/AWSAFTExecution)"
  }
}
