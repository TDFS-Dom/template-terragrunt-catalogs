locals {
  # Support both single bucket (legacy) and multiple buckets
  # Normalize bucket configurations with proper defaults
  normalized_buckets = {
    for key, config in var.s3_buckets : key => {
      bucket_name                  = config.bucket_name
      force_destroy               = try(config.force_destroy, false)
      object_lock_enabled         = try(config.object_lock_enabled, false)
      versioning                  = {
        status     = try(config.versioning.status, true)
        mfa        = try(config.versioning.mfa, null)
        mfa_delete = try(config.versioning.mfa_delete, false)
      }
      kms_key_arn                 = try(config.kms_key_arn, null)
      sse_algorithm               = try(config.sse_algorithm, "aws:kms")
      server_access_logging       = try(config.server_access_logging, null)
      cors_rule                   = try(config.cors_rule, [])
      lifecycle_rule              = try(config.lifecycle_rule, [])
      metric_configuration        = try(config.metric_configuration, [])
      public_access_block         = {
        block_public_acls       = try(config.public_access_block.block_public_acls, true)
        block_public_policy     = try(config.public_access_block.block_public_policy, true)
        restrict_public_buckets = try(config.public_access_block.restrict_public_buckets, true)
        ignore_public_acls      = try(config.public_access_block.ignore_public_acls, true)
      }
      acl                         = try(config.acl, null)
      policy                      = try(config.policy, null)
      attach_policy               = try(config.attach_policy, "deny-insecure")
      encrypted_uploads_only      = try(config.encrypted_uploads_only, false)
      control_object_ownership    = try(config.control_object_ownership, true)
      object_ownership            = try(config.object_ownership, "BucketOwnerPreferred")
      acl_grant                   = try(config.acl_grant, [])
      tags                        = try(config.tags, {})
      expected_bucket_owner       = try(config.expected_bucket_owner, null)
    }
  }

  effective_buckets = length(var.s3_buckets) > 0 ? local.normalized_buckets : (
    var.s3_bucket_name != "" ? {
      default = {
        bucket_name                  = var.s3_bucket_name
        force_destroy               = var.s3_force_destroy
        object_lock_enabled         = var.s3_object_lock_enabled
        versioning                  = var.s3_versioning
        kms_key_arn                 = var.s3_kms_key_arn
        sse_algorithm               = var.s3_sse_algorithm
        server_access_logging       = var.s3_server_access_logging
        cors_rule                   = var.s3_cors_rule
        lifecycle_rule              = var.s3_lifecycle_rule
        metric_configuration        = var.s3_metric_configuration
        public_access_block         = var.s3_public_access_block
        acl                         = var.s3_acl
        policy                      = var.s3_policy
        attach_policy               = var.s3_attach_policy
        encrypted_uploads_only      = var.s3_encrypted_uploads_only
        control_object_ownership    = var.s3_control_object_ownership
        object_ownership            = var.s3_object_ownership
        acl_grant                   = var.s3_acl_grant
        tags                        = var.s3_tags
        expected_bucket_owner       = var.s3_expected_bucket_owner
      }
    } : {}
  )

  # Generate bucket names with proper formatting
  bucket_names = {
    for key, config in local.effective_buckets : key => 
    var.no_prefix_postfix_bucket_name ? config.bucket_name : 
    format("%s",config.bucket_name)
  }

  # Legacy variables for backward compatibility
  s3_bucket_name        = length(local.effective_buckets) > 0 ? values(local.bucket_names)[0] : ""
  replication_role_name = format("%s-%s", var.master_prefix, var.replication_role_name_suffix)
  create_s3             = var.create_s3 && length(local.effective_buckets) > 0
  cors_rules            = try(jsondecode(var.s3_cors_rule), var.s3_cors_rule)
  metric_configuration  = try(jsondecode(var.s3_metric_configuration), var.s3_metric_configuration)
  lifecycle_rules       = try(jsondecode(var.s3_lifecycle_rule), var.s3_lifecycle_rule)
  grants                = try(jsondecode(var.s3_acl_grant), var.s3_acl_grant)

  # Replication
  enable_replication      = var.enable_replication && length(var.s3_tags) > 0
  destination_bucket_name = local.enable_replication ? var.replication_destination_bucket : ""
}
