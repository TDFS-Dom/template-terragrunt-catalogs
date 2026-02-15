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
  
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/dynamodb"
}

inputs = {
  # Global DynamoDB configuration
  create_dynamodb                     = try(values.create_dynamodb, true)
  no_prefix_postfix_table_name       = try(values.no_prefix_postfix_table_name, false)
  master_prefix                      = try(values.master_prefix, "dev")
  aws_region                         = try(values.aws_region, "ap-southeast-1")
  assume_role                        = try(values.assume_role, null)
  tags                              = try(values.tags, {})
  
  # Legacy single table support (backward compatibility)
  table_name                        = try(values.table_name, try(values.name, ""))
  billing_mode                      = try(values.billing_mode, "PAY_PER_REQUEST")
  hash_key                         = try(values.hash_key, "id")
  range_key                        = try(values.range_key, null)
  read_capacity                    = try(values.read_capacity, 5)
  write_capacity                   = try(values.write_capacity, 5)
  stream_enabled                   = try(values.stream_enabled, false)
  stream_view_type                 = try(values.stream_view_type, "NEW_AND_OLD_IMAGES")
  table_class                      = try(values.table_class, "STANDARD")
  attributes                       = try(values.attributes, [])
  local_secondary_indexes          = try(values.local_secondary_indexes, [])
  global_secondary_indexes         = try(values.global_secondary_indexes, [])
  replicas                         = try(values.replicas, [])
  ttl                             = try(values.ttl, null)
  server_side_encryption          = try(values.server_side_encryption, null)
  point_in_time_recovery          = try(values.point_in_time_recovery, false)
  autoscaling                     = try(values.autoscaling, null)
  table_tags                      = try(values.table_tags, {})
  
  # New multiple tables support
  dynamodb_tables = try(values.dynamodb_tables, {})
}