include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sqs"
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  # Extract the variables we need for easy access
  # Extract out common variables for reuse
  env = local.environment_vars.locals
  aws_region = local.region_vars.locals.aws_region
  account_id = local.account_vars.locals.aws_account_id
}

inputs = {
  # New multi-queue structure (takes precedence if provided)
  queues = try(values.queues, {})
  account_id = local.account_id
  aws_region = local.aws_region
  # Legacy single queue support (for backward compatibility)
  name                        = try(values.name, null)
  delay_seconds              = try(values.delay_seconds, null)
  max_message_size           = try(values.max_message_size, null)
  message_retention_seconds  = try(values.message_retention_seconds, null)
  receive_wait_time_seconds  = try(values.receive_wait_time_seconds, null)
  redrive_policy             = try(values.redrive_policy, null)
  redrive_allow_policy       = try(values.redrive_allow_policy, null)
  fifo_queue                 = try(values.fifo_queue, null)
  content_based_deduplication = try(values.content_based_deduplication, null)
  deduplication_scope        = try(values.deduplication_scope, null)
  fifo_throughput_limit      = try(values.fifo_throughput_limit, null)
  kms_master_key_id          = try(values.kms_master_key_id, null)
  kms_data_key_reuse_period_seconds = try(values.kms_data_key_reuse_period_seconds, null)
  sqs_managed_sse_enabled    = try(values.sqs_managed_sse_enabled, null)
  policy                     = try(values.policy, null)
  visibility_timeout_seconds = try(values.visibility_timeout_seconds, null)
  dead_letter_queue          = try(values.dead_letter_queue, null)
  allow_sns_topics           = try(values.allow_sns_topics, [])
  tags                       = try(values.tags, {})
}