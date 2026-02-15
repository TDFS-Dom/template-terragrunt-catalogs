variable "user_pools" {
  description = "Map of user pool configurations"
  type = map(object({
    username_attributes      = list(string)
    auto_verified_attributes = list(string)
    custom_attributes        = list(string)
    lambda_triggers          = optional(object({
      create_auth_challenge          = optional(bool, false)
      custom_message                 = optional(bool, false)
      define_auth_challenge          = optional(bool, false)
      post_authentication            = optional(bool, false)
      post_confirmation              = optional(bool, false)
      pre_authentication             = optional(bool, false)
      pre_sign_up                    = optional(bool, false)
      pre_token_generation           = optional(bool, false)
      user_migration                 = optional(bool, false)
      verify_auth_challenge_response = optional(bool, false)
    }), {})
  }))
}
variable "secret_key_patterns" {
  description = "Pattern for generating secret key names. Use {TYPE} as placeholder"
  type = object({
    user_pool_id  = string
    client_id     = string
    client_secret = string
  })
  default = {
    user_pool_id  = "AWS_COGNITO_{TYPE}_USER_POOL_ID"
    client_id     = "AWS_COGNITO_{TYPE}_CLIENT_ID"
    client_secret = "AWS_COGNITO_{TYPE}_CLIENT_SECRET"
  }
}


variable "tags" {
  description = "A map of tags to apply to all Cognito resources"
  type        = map(string)
  default     = {}
}


# variables.tf
variable "secrets_manager_name" {
  description = "Name of the AWS Secrets Manager secret to store Cognito credentials"
  type        = string
  default     = "cognito-credentials"
}

variable "secrets_manager_description" {
  description = "Description for the AWS Secrets Manager secret"
  type        = string
  default     = "Cognito User Pool and Client credentials"
}

variable "cognito_sms_role_name" {
  description = "Name of the Cognito SMS role"
  type        = string
  default     = "cognito-sms-role"
}

# Lambda Configuration Variables
variable "enable_lambda_triggers" {
  description = "Enable Lambda triggers for Cognito user pools"
  type        = bool
  default     = false
}

variable "lambda_config" {
  description = "Configuration for Lambda functions used as Cognito triggers"
  type = object({
    # VPC Configuration (required when enable_lambda_triggers is true)
    vpc_id                 = optional(string)
    vpc_subnet_ids         = list(string)
    vpc_security_group_ids = list(string)
    
    # Lambda Runtime Configuration
    runtime                = optional(string, "python3.9")
    timeout                = optional(number, 30)
    memory_size            = optional(number, 128)
    
    # Code Configuration
    source_code_bucket     = optional(string)
    source_code_key_prefix = optional(string, "cognito-triggers/")
    
    # Environment Variables
    environment_variables  = optional(map(string), {})
    
    # IAM Configuration
    additional_policy_arns = optional(list(string), [])
    
    # CloudWatch Logs
    log_retention_in_days  = optional(number, 14)
    
    # Lambda Function Names (will be prefixed with user pool name)
    function_name_prefix   = optional(string, "cognito-trigger")
  })
  default = {
    vpc_id                 = null
    vpc_subnet_ids         = []
    vpc_security_group_ids = []
  }
}

variable "lambda_trigger_configs" {
  description = "Specific configuration for each Lambda trigger type"
  type = map(object({
    handler              = string
    source_code_filename = string
    description          = optional(string)
    environment_variables = optional(map(string), {})
  }))
  default = {
    create_auth_challenge = {
      handler              = "create_auth_challenge.handler"
      source_code_filename = "create_auth_challenge.zip"
      description          = "Cognito Create Auth Challenge trigger"
    }
    custom_message = {
      handler              = "custom_message.handler" 
      source_code_filename = "custom_message.zip"
      description          = "Cognito Custom Message trigger"
    }
    define_auth_challenge = {
      handler              = "define_auth_challenge.handler"
      source_code_filename = "define_auth_challenge.zip"
      description          = "Cognito Define Auth Challenge trigger"
    }
    post_authentication = {
      handler              = "post_authentication.handler"
      source_code_filename = "post_authentication.zip"
      description          = "Cognito Post Authentication trigger"
    }
    post_confirmation = {
      handler              = "post_confirmation.handler"
      source_code_filename = "post_confirmation.zip"
      description          = "Cognito Post Confirmation trigger"
    }
    pre_authentication = {
      handler              = "pre_authentication.handler"
      source_code_filename = "pre_authentication.zip"
      description          = "Cognito Pre Authentication trigger"
    }
    pre_sign_up = {
      handler              = "pre_sign_up.handler"
      source_code_filename = "pre_sign_up.zip"
      description          = "Cognito Pre Sign Up trigger"
    }
    pre_token_generation = {
      handler              = "pre_token_generation.handler"
      source_code_filename = "pre_token_generation.zip"
      description          = "Cognito Pre Token Generation trigger"
    }
    user_migration = {
      handler              = "user_migration.handler"
      source_code_filename = "user_migration.zip"
      description          = "Cognito User Migration trigger"
    }
    verify_auth_challenge_response = {
      handler              = "verify_auth_challenge_response.handler"
      source_code_filename = "verify_auth_challenge_response.zip"
      description          = "Cognito Verify Auth Challenge Response trigger"
    }
  }
}

# VPC Auto-detection and Security Group Variables
variable "auto_detect_vpc" {
  description = "Automatically detect VPC and private subnets for Lambda functions"
  type        = bool
  default     = false
}

variable "vpc_filter_tags" {
  description = "Tags to filter VPC when auto-detecting"
  type        = map(string)
  default     = {}
}

variable "private_subnet_filter_tags" {
  description = "Additional tags to filter private subnets when auto-detecting"
  type        = map(string)
  default     = {}
}

variable "create_lambda_security_group" {
  description = "Create security group for Lambda functions"
  type        = bool
  default     = false
}

variable "lambda_security_group_name_prefix" {
  description = "Name prefix for the Lambda security group"
  type        = string
  default     = "cognito-lambda"
}

variable "additional_security_group_rules" {
  description = "Additional security group rules for Lambda functions"
  type = map(object({
    type                     = string
    from_port                = number
    to_port                  = number
    protocol                 = string
    cidr_blocks              = optional(list(string))
    source_security_group_id = optional(string)
    description              = string
  }))
  default = {}
}