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
  
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/s3"

}
inputs = {
  # Global S3 configuration
  create_s3                     = try(values.create_s3, true)
  no_prefix_postfix_bucket_name = try(values.no_prefix_postfix_bucket_name, false)
  master_prefix                 = try(values.master_prefix, "dev")
  aws_region                    = try(values.aws_region, "ap-southeast-1")
  assume_role                   = try(values.assume_role, null)
  tags                          = try(values.tags, {})
  
  # Legacy single bucket support (backward compatibility)
  s3_bucket_name               = try(values.s3_bucket_name, try(values.name, ""))
  s3_force_destroy             = try(values.s3_force_destroy, true)
  s3_object_lock_enabled       = try(values.s3_object_lock_enabled, false)
  s3_versioning                = try(values.s3_versioning, { status = true })
  s3_kms_key_arn              = try(values.s3_kms_key_arn, null)
  s3_sse_algorithm            = try(values.s3_sse_algorithm, "aws:kms")
  s3_server_access_logging    = try(values.s3_server_access_logging, null)
  s3_cors_rule                = try(values.s3_cors_rule, [])
  s3_lifecycle_rule           = try(values.s3_lifecycle_rule, [])
  s3_metric_configuration     = try(values.s3_metric_configuration, [])
  s3_public_access_block      = try(values.s3_public_access_block, {
    block_public_acls       = true
    block_public_policy     = true
    restrict_public_buckets = true
    ignore_public_acls      = true
  })
  s3_acl                      = try(values.s3_acl, null)
  s3_policy                   = try(values.s3_policy, null)
  s3_attach_policy            = try(values.s3_attach_policy, "deny-insecure")
  s3_encrypted_uploads_only   = try(values.s3_encrypted_uploads_only, false)
  s3_control_object_ownership = try(values.s3_control_object_ownership, true)
  s3_object_ownership         = try(values.s3_object_ownership, "BucketOwnerPreferred")
  s3_acl_grant               = try(values.s3_acl_grant, [])
  s3_tags                    = try(values.s3_tags, {})
  s3_expected_bucket_owner   = try(values.s3_expected_bucket_owner, null)
  
  # New multiple buckets support
  s3_buckets = try(values.s3_buckets, {})
  
  # Notification configurations (global settings)
  eventbridge           = try(values.eventbridge, false)
  lambda_notifications  = try(values.lambda_notifications, {})
  sqs_notifications     = try(values.sqs_notifications, {})
  sns_notifications     = try(values.sns_notifications, {})
  
  # Replication settings
  enable_replication                      = try(values.enable_replication, false)
  create_replication_role                 = try(values.create_replication_role, true)
  replication_role_description            = try(values.replication_role_description, null)
  replication_role_path                   = try(values.replication_role_path, "/")
  replication_role_max_session_duration   = try(values.replication_role_max_session_duration, 3600)
  replication_role_force_detach_policies  = try(values.replication_role_force_detach_policies, false)
  replication_role_permissions_boundary_arn = try(values.replication_role_permissions_boundary_arn, null)
  replication_role_additional_tags        = try(values.replication_role_additional_tags, {})
  replication_destination_bucket          = try(values.replication_destination_bucket, "")
  replication_configuration               = try(values.replication_configuration, {})
  replication_custom_policy_arn           = try(values.replication_custom_policy_arn, null)
  source_s3_bucket_arn                    = try(values.source_s3_bucket_arn, null)
  replication_role_name_suffix            = try(values.replication_role_name_suffix, "s3-replication-role")
  
  # Object lock configuration
  object_lock_configuration               = try(values.object_lock_configuration, {})
  expected_bucket_owner                   = try(values.expected_bucket_owner, null)
  object_lock_replication_token           = try(values.object_lock_replication_token, null)
}
