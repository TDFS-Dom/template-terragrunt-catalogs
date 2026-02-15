include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/cognito"
}

# Dependencies - VPC must be created before Cognito (for Lambda triggers)
# This dependency is conditional - only needed when Lambda triggers are enabled
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    private_subnets = ["abc"]
    vpc_id          = "abc"
  }
}
locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract the variables we need for easy access
  # Extract out common variables for reuse
  env = local.environment_vars.locals
}
inputs = {
  user_pools = values.user_pools
  secrets_manager_name = values.secrets_manager_name
  cognito_sms_role_name = values.cognito_sms_role_name
  
  # Lambda Triggers Configuration
  enable_lambda_triggers = try(values.enable_lambda_triggers, false)
  lambda_config = merge(
    try(values.lambda_config, {}),
    {
      # Use VPC dependency outputs - fallback to explicit config or empty
      vpc_id = try(dependency.vpc.outputs.vpc_id, try(values.lambda_config.vpc_id, null))
      vpc_subnet_ids = try(dependency.vpc.outputs.private_subnets, try(values.lambda_config.vpc_subnet_ids, []))
      vpc_security_group_ids = try(values.lambda_config.vpc_security_group_ids, [])
    }
  )
  lambda_trigger_configs = try(values.lambda_trigger_configs, {})
  
  # Disable auto-detection since we're using dependency outputs
  auto_detect_vpc = false
  
  # VPC dependency configuration
  vpc_config_path = try(values.vpc_config_path, "../global")
  
  # Security Group Auto-creation Configuration
  create_lambda_security_group = try(values.create_lambda_security_group, true)  # Default to auto-create
  lambda_security_group_name_prefix = try(values.lambda_security_group_name_prefix, 
    "${local.env.master_prefix}-cognito-lambda"
  )
  additional_security_group_rules = try(values.additional_security_group_rules, {})
  
  tags = try(values.tags, {})
}
