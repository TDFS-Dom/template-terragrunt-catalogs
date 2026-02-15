include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  // NOTE: Take note that this source here uses
  // a Git URL instead of a local path.
  //
  // This is because units and stacks are generated
  // as shallow directories when consumed.
  //
  // Assume that a user consuming this unit will exclusively have access
  // to the directory this file is in, and nothing else in this repository.
  
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/lambda"
}

inputs = {
  # Core Lambda Configuration
  create_function       = try(values.create_function, true)
  function_name         = try(values.function_name, "example-function")
  function_name_override = try(values.function_name_override, null)
  name_prefix           = try(values.name_prefix, "dev")
  description           = try(values.description, "Lambda function created by Terragrunt")
  
  # Code Configuration
  package_type      = try(values.package_type, "Zip")
  filename          = try(values.filename, null)
  s3_bucket         = try(values.s3_bucket, null)
  s3_key            = try(values.s3_key, null)
  s3_object_version = try(values.s3_object_version, null)
  image_uri         = try(values.image_uri, null)
  source_code_hash  = try(values.source_code_hash, null)
  
  # Runtime Configuration
  runtime         = try(values.runtime, "python3.9")
  handler         = try(values.handler, "index.handler")
  timeout         = try(values.timeout, 30)
  memory_size     = try(values.memory_size, 128)
  architectures   = try(values.architectures, ["x86_64"])
  layers          = try(values.layers, [])
  publish         = try(values.publish, false)
  reserved_concurrent_executions = try(values.reserved_concurrent_executions, -1)
  
  # Environment Configuration
  environment_variables = try(values.environment_variables, {})
  
  # VPC Configuration
  vpc_subnet_ids         = try(values.vpc_subnet_ids, null)
  vpc_security_group_ids = try(values.vpc_security_group_ids, null)
  
  # IAM Configuration
  create_role             = try(values.create_role, true)
  lambda_role_arn         = try(values.lambda_role_arn, null)
  additional_policy_arns  = try(values.additional_policy_arns, [])
  custom_policy           = try(values.custom_policy, null)
  
  # CloudWatch Logs Configuration
  create_log_group        = try(values.create_log_group, true)
  log_retention_in_days   = try(values.log_retention_in_days, 14)
  log_kms_key_id          = try(values.log_kms_key_id, null)
  
  # Security Configuration
  kms_key_arn             = try(values.kms_key_arn, null)
  dead_letter_target_arn  = try(values.dead_letter_target_arn, null)
  tracing_mode            = try(values.tracing_mode, null)
  
  # Image Configuration (for container images)
  image_config = try(values.image_config, null)
  
  # Lambda Permissions
  allow_api_gateway_invoke      = try(values.allow_api_gateway_invoke, false)
  api_gateway_source_arn        = try(values.api_gateway_source_arn, null)
  allow_s3_invoke               = try(values.allow_s3_invoke, false)
  s3_source_arn                 = try(values.s3_source_arn, null)
  allow_cloudwatch_events_invoke = try(values.allow_cloudwatch_events_invoke, false)
  cloudwatch_events_source_arn  = try(values.cloudwatch_events_source_arn, null)
  
  # Lambda Alias Configuration
  create_alias                          = try(values.create_alias, false)
  alias_name                            = try(values.alias_name, "live")
  alias_description                     = try(values.alias_description, null)
  alias_function_version                = try(values.alias_function_version, null)
  alias_routing_additional_version_weights = try(values.alias_routing_additional_version_weights, null)
  
  # Tags
  tags          = try(values.tags, {})
  function_tags = try(values.function_tags, {})
}