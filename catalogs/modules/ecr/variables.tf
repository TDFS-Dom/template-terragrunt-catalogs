################################################################################
# ECR Variables
################################################################################

variable "create_ecr" {
  default     = true
  type        = bool
  description = "A boolean flag to enable/disable module ECR"
  validation {
    condition     = contains([true, false], var.create_ecr)
    error_message = "Valid values for variable: create_ecr are `true`, `false`."
  }
}

variable "iam_principal_read_write_access" {
  type        = list(string)
  description = "Principal ARNs to provide with read write access to the ECR"
  default     = []
  validation {
    condition = (length(var.iam_principal_read_write_access) > 0 ? alltrue([
      for arn in var.iam_principal_read_write_access : can(regex("^arn:aws:iam::[[:digit:]]{12}:.+", arn))
    ]) : length(var.iam_principal_read_write_access) == 0)
    error_message = "Valid values for variable: all value must be a valid Principal ARNs. (ex: arn:aws:iam::123456789012:root)"
  }
}

variable "iam_principal_readonly_access" {
  type        = list(string)
  description = "Principal ARNs to provide with readonly access to the ECR"
  default     = []
  validation {
    condition = (length(var.iam_principal_readonly_access) > 0 ? alltrue([
      for arn in var.iam_principal_readonly_access : can(regex("^arn:aws:iam::[[:digit:]]{12}:.+", arn))
    ]) : length(var.iam_principal_readonly_access) == 0)
    error_message = "Valid values for variable: all value must be a valid Principal ARNs. (ex: arn:aws:iam::123456789012:root)"
  }
}

variable "service_principal_readonly_access" {
  type        = list(string)
  description = "Service Principal to provide with readonly access to the ECR"
  default     = []
  validation {
    condition = (length(var.service_principal_readonly_access) > 0 ? alltrue([
      for arn in var.service_principal_readonly_access : can(regex("^[a-z0-9]+([-.]{1}[a-z0-9]+)*.amazonaws.com$", arn))
    ]) : length(var.service_principal_readonly_access) == 0)
    error_message = "Valid values for variable: all value must be a valid aws principal servies. (ex: codebuild.amazonaws.com)"
  }
}

variable "service_principal_read_write_access" {
  type        = list(string)
  description = "service Principal to provide with read write access to the ECR"
  default     = []
  validation {
    condition = (length(var.service_principal_read_write_access) > 0 ? alltrue([
      for arn in var.service_principal_read_write_access : can(regex("^[a-z0-9]+([-.]{1}[a-z0-9]+)*.amazonaws.com$", arn))
    ]) : length(var.service_principal_read_write_access) == 0)
    error_message = "Valid values for variable: all value must be a valid aws principal servies. (ex: codebuild.amazonaws.com)"
  }
}


variable "scan_images_on_push" {
  type        = bool
  default     = true
  description = "Indicates whether images are scanned after being pushed to the repository (true) or not (false)"
  validation {
    condition     = contains([true, false], var.scan_images_on_push)
    error_message = "Valid values for variable: scan_images_on_push are `true`, `false`."
  }
}

variable "max_image_count" {
  type        = number
  description = "How many Docker Image versions AWS ECR will store"
  default     = 20
  validation {
    condition     = var.max_image_count > 0
    error_message = "Valid values for variable: max_image_count must be greater than 0."
  }
}

variable "image_names" {
  type        = list(string)
  default     = []
  description = "List of Docker local image names, used as repository names for AWS ECR"
  validation {
    condition     = length(var.image_names) > 0
    error_message = "Valid values for variable: image_names cannot be empty."
  }
}

variable "image_tag_mutability" {
  type        = string
  default     = "IMMUTABLE"
  description = "The tag mutability setting for the repository. Must be one of: `MUTABLE` or `IMMUTABLE`"
  validation {
    condition     = contains(["IMMUTABLE", "MUTABLE"], var.image_tag_mutability)
    error_message = "Valid values for variable: image_tag_mutability are `IMMUTABLE`, `MUTABLE`."
  }
}

variable "enable_lifecycle_policy" {
  type        = bool
  default     = true
  description = "Set to false to prevent the module from adding any lifecycle policies to any repositories"
  validation {
    condition     = contains([true, false], var.enable_lifecycle_policy)
    error_message = "Valid values for variable: enable_lifecycle_policy are `true`, `false`."
  }
}

variable "protected_tags" {
  type        = set(string)
  description = "Name of image tags prefixes that should not be destroyed. Useful if you tag images with names like `dev`, `staging`, and `prod`"
  default     = []
}

variable "encryption_configuration" {
  type = object({
    encryption_type = string
    kms_key_id      = optional(string)
  })
  description = "ECR encryption configuration"
  default = {
    encryption_type = "KMS"
  }
}

################################################################################
# Common Variables
################################################################################

variable "tags" {
  description = "A map of tags to add to all resources."
  type        = map(string)
  default     = {}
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
