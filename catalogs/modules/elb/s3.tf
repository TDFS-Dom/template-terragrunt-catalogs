module "s3" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/s3"
  s3_bucket_name                 = var.s3_bucket_name
  s3_server_access_logging       = var.s3_server_access_logging
  s3_acl                         = var.s3_acl
  s3_policy                      = try(data.aws_iam_policy_document.elb_logs_bucket_data[0].json, "")
  create_s3                      = local.enabled_s3
  s3_sse_algorithm               = var.s3_sse_algorithm
  s3_kms_key_arn                 = var.s3_kms_key_arn
  s3_lifecycle_rule              = var.s3_lifecycle_rule
  s3_public_access_block         = var.s3_public_access_block
  enable_replication             = var.enable_replication
  create_replication_role        = var.create_replication_role
  replication_configuration      = var.replication_configuration
  replication_destination_bucket = var.replication_destination_bucket
  s3_tags                        = var.s3_tags
  tags                           = var.tags
  master_prefix                  = var.master_prefix
  aws_region                     = var.aws_region
  assume_role                    = var.assume_role
}
