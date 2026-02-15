include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sns"
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract the variables we need for easy access
  # Extract out common variables for reuse
  env = local.environment_vars.locals
  aws_region = local.region_vars.locals.aws_region
  account_id = local.account_vars.locals.aws_account_id
}
dependency "sqs" {
  config_path = values.sqs_config_path
  mock_outputs = {
    queues = {
      mock = {
        arn = "mock"
      }
    }
  }
}
inputs = {
  # New multi-topic structure (takes precedence if provided)
  topics = try(values.topics, {})
  account_id = local.account_id
  aws_region = local.aws_region
  # Legacy single topic support (for backward compatibility)
  name                = try(values.name, null)
  display_name        = try(values.display_name, null)
  policy              = try(values.policy, null)
  delivery_policy     = try(values.delivery_policy, null)
  fifo_topic          = try(values.fifo_topic, null)
  content_based_deduplication = try(values.content_based_deduplication, null)
  kms_master_key_id   = try(values.kms_master_key_id, null)
  subscriptions       = try(values.subscriptions, [])
  tags                = try(values.tags, {})

  # Feedback configurations
  application_success_feedback_role_arn = try(values.application_success_feedback_role_arn, null)
  application_success_feedback_sample_rate = try(values.application_success_feedback_sample_rate, null)
  application_failure_feedback_role_arn = try(values.application_failure_feedback_role_arn, null)
  http_success_feedback_role_arn = try(values.http_success_feedback_role_arn, null)
  http_success_feedback_sample_rate = try(values.http_success_feedback_sample_rate, null)
  http_failure_feedback_role_arn = try(values.http_failure_feedback_role_arn, null)
  lambda_success_feedback_role_arn = try(values.lambda_success_feedback_role_arn, null)
  lambda_success_feedback_sample_rate = try(values.lambda_success_feedback_sample_rate, null)
  lambda_failure_feedback_role_arn = try(values.lambda_failure_feedback_role_arn, null)
  sqs_success_feedback_role_arn = try(values.sqs_success_feedback_role_arn, null)
  sqs_success_feedback_sample_rate = try(values.sqs_success_feedback_sample_rate, null)
  sqs_failure_feedback_role_arn = try(values.sqs_failure_feedback_role_arn, null)
  signature_version   = try(values.signature_version, null)
  tracing_config      = try(values.tracing_config, null)
  allow_sqs_queues    = try(values.allow_sqs_queues, [])
}