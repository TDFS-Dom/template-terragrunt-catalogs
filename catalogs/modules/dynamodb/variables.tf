variable "create_dynamodb" {
  description = "Controls if DynamoDB resources should be created"
  type        = bool
  default     = true
}

variable "no_prefix_postfix_table_name" {
  description = "Flag to disable adding prefix and postfix to table names"
  type        = bool
  default     = false
}

variable "master_prefix" {
  description = "Master prefix for naming convention"
  type        = string
  default     = ""
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "assume_role" {
  description = "IAM role to assume for DynamoDB operations"
  type        = string
  default     = null
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}

# Legacy single table support (backward compatibility)
variable "table_name" {
  description = "Name of the DynamoDB table (legacy support)"
  type        = string
  default     = ""
}

variable "billing_mode" {
  description = "Controls how you are charged for read and write throughput"
  type        = string
  default     = "PAY_PER_REQUEST"
  validation {
    condition     = contains(["PROVISIONED", "PAY_PER_REQUEST"], var.billing_mode)
    error_message = "billing_mode must be either PROVISIONED or PAY_PER_REQUEST."
  }
}

variable "hash_key" {
  description = "The attribute to use as the hash (partition) key"
  type        = string
  default     = ""
}

variable "range_key" {
  description = "The attribute to use as the range (sort) key"
  type        = string
  default     = null
}

variable "read_capacity" {
  description = "The number of read units for this table"
  type        = number
  default     = 5
}

variable "write_capacity" {
  description = "The number of write units for this table"
  type        = number
  default     = 5
}

variable "stream_enabled" {
  description = "Indicates whether Streams are to be enabled (true) or disabled (false)"
  type        = bool
  default     = false
}

variable "stream_view_type" {
  description = "When an item in the table is modified, StreamViewType determines what information is written to the table's stream"
  type        = string
  default     = "NEW_AND_OLD_IMAGES"
  validation {
    condition = contains([
      "KEYS_ONLY",
      "NEW_IMAGE",
      "OLD_IMAGE",
      "NEW_AND_OLD_IMAGES"
    ], var.stream_view_type)
    error_message = "stream_view_type must be one of KEYS_ONLY, NEW_IMAGE, OLD_IMAGE, or NEW_AND_OLD_IMAGES."
  }
}

variable "table_class" {
  description = "The storage class of the table"
  type        = string
  default     = "STANDARD"
  validation {
    condition     = contains(["STANDARD", "STANDARD_INFREQUENT_ACCESS"], var.table_class)
    error_message = "table_class must be either STANDARD or STANDARD_INFREQUENT_ACCESS."
  }
}

variable "attributes" {
  description = "List of nested attribute definitions"
  type = list(object({
    name = string
    type = string
  }))
  default = []
}

variable "local_secondary_indexes" {
  description = "Describe a LSI on the table"
  type = list(object({
    name               = string
    range_key          = string
    projection_type    = string
    non_key_attributes = list(string)
  }))
  default = []
}

variable "global_secondary_indexes" {
  description = "Describe a GSI for the table"
  type = list(object({
    name               = string
    hash_key           = string
    range_key          = string
    projection_type    = string
    non_key_attributes = list(string)
    read_capacity      = number
    write_capacity     = number
    autoscaling = object({
      read = object({
        max_capacity = number
        min_capacity = number
        target_value = number
      })
      write = object({
        max_capacity = number
        min_capacity = number
        target_value = number
      })
    })
  }))
  default = []
}

variable "replicas" {
  description = "Configuration block(s) with DynamoDB Global Tables V2 (version 2019.11.21) replication configurations"
  type = list(object({
    region_name            = string
    kms_key_arn           = string
    propagate_tags        = bool
    point_in_time_recovery = bool
  }))
  default = []
}

variable "ttl" {
  description = "Defines ttl"
  type = object({
    attribute_name = string
    enabled        = bool
  })
  default = null
}

variable "server_side_encryption" {
  description = "Encryption at rest options"
  type = object({
    enabled     = bool
    kms_key_arn = string
  })
  default = null
}

variable "point_in_time_recovery" {
  description = "Whether to enable point-in-time recovery"
  type        = bool
  default     = false
}

variable "autoscaling" {
  description = "Map of autoscaling configurations for the table"
  type = object({
    read = object({
      max_capacity = number
      min_capacity = number
      target_value = number
    })
    write = object({
      max_capacity = number
      min_capacity = number
      target_value = number
    })
  })
  default = null
}

variable "table_tags" {
  description = "Additional tags for the table"
  type        = map(string)
  default     = {}
}

# New multiple tables support
variable "dynamodb_tables" {
  description = "Map of DynamoDB table configurations for multiple tables"
  type = map(object({
    billing_mode             = optional(string, "PAY_PER_REQUEST")
    hash_key                = optional(string, "id")
    range_key               = optional(string, null)
    read_capacity           = optional(number, 5)
    write_capacity          = optional(number, 5)
    stream_enabled          = optional(bool, false)
    stream_view_type        = optional(string, "NEW_AND_OLD_IMAGES")
    table_class             = optional(string, "STANDARD")
    point_in_time_recovery  = optional(bool, false)
    attributes = optional(list(object({
      name = string
      type = string
    })), [])
    local_secondary_indexes = optional(list(object({
      name               = string
      range_key          = string
      projection_type    = string
      non_key_attributes = optional(list(string), [])
    })), [])
    global_secondary_indexes = optional(list(object({
      name               = string
      hash_key           = string
      range_key          = optional(string, null)
      projection_type    = string
      non_key_attributes = optional(list(string), [])
      read_capacity      = optional(number, 5)
      write_capacity     = optional(number, 5)
      autoscaling = optional(object({
        read = optional(object({
          max_capacity = number
          min_capacity = number
          target_value = number
        }), null)
        write = optional(object({
          max_capacity = number
          min_capacity = number
          target_value = number
        }), null)
      }), null)
    })), [])
    replicas = optional(list(object({
      region_name            = string
      kms_key_arn           = optional(string, null)
      propagate_tags        = optional(bool, true)
      point_in_time_recovery = optional(bool, false)
    })), [])
    ttl = optional(object({
      attribute_name = string
      enabled        = bool
    }), null)
    server_side_encryption = optional(object({
      enabled     = bool
      kms_key_arn = optional(string, null)
    }), null)
    autoscaling = optional(object({
      read = optional(object({
        max_capacity = number
        min_capacity = number
        target_value = number
      }), null)
      write = optional(object({
        max_capacity = number
        min_capacity = number
        target_value = number
      }), null)
    }), null)
    tags = optional(map(string), {})
  }))
  default = {}
}