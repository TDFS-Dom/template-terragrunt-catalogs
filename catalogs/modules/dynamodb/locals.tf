locals {
  create_dynamodb = var.create_dynamodb

  # Legacy single table configuration
  legacy_table_config = var.table_name != "" ? {
    default = {
      billing_mode             = var.billing_mode
      hash_key                = var.hash_key
      range_key               = var.range_key
      read_capacity           = var.read_capacity
      write_capacity          = var.write_capacity
      stream_enabled          = var.stream_enabled
      stream_view_type        = var.stream_view_type
      table_class             = var.table_class
      attributes              = var.attributes
      local_secondary_indexes = var.local_secondary_indexes
      global_secondary_indexes = var.global_secondary_indexes
      replicas                = var.replicas
      ttl                     = var.ttl
      server_side_encryption  = var.server_side_encryption
      point_in_time_recovery  = var.point_in_time_recovery
      autoscaling             = var.autoscaling
      tags                    = var.table_tags
    }
  } : {}

  # Merge legacy and new configurations
  all_tables = merge(local.legacy_table_config, var.dynamodb_tables)

  # Effective tables configuration with proper defaults
  effective_tables = {
    for k, v in local.all_tables : k => {
      billing_mode             = v.billing_mode
      hash_key                = v.hash_key
      range_key               = v.range_key
      read_capacity           = v.read_capacity
      write_capacity          = v.write_capacity
      stream_enabled          = v.stream_enabled
      stream_view_type        = v.stream_view_type
      table_class             = v.table_class
      attributes              = local.filtered_attributes[k]
      local_secondary_indexes = v.local_secondary_indexes
      global_secondary_indexes = v.global_secondary_indexes
      replicas                = v.replicas
      ttl                     = v.ttl
      server_side_encryption  = v.server_side_encryption
      point_in_time_recovery  = v.point_in_time_recovery
      autoscaling             = v.autoscaling
      tags                    = v.tags
    }
  }

  # Filter attributes to only include those used in keys or indexes
  filtered_attributes = {
    for k, v in local.all_tables : k => [
      for attr in v.attributes : attr
      if contains(local.required_attributes[k], attr.name)
    ]
  }

  # Determine which attributes are required (used in keys or indexes)
  required_attributes = {
    for k, v in local.all_tables : k => distinct(concat(
      # Primary key attributes
      compact([v.hash_key, v.range_key]),
      # LSI attributes
      flatten([
        for lsi in v.local_secondary_indexes : [lsi.range_key]
      ]),
      # GSI attributes
      flatten([
        for gsi in v.global_secondary_indexes : compact([gsi.hash_key, gsi.range_key])
      ])
    ))
  }

  # Generate table names with proper naming convention
  table_names = {
    for k, v in local.effective_tables : k => var.no_prefix_postfix_table_name ? (
      k == "default" ? var.table_name : k
    ) : (
      var.master_prefix != "" ? (
        # Check if key already starts with master_prefix to avoid duplication
        startswith(k, var.master_prefix) ? k : "${var.master_prefix}-${k == "default" ? var.table_name : k}"
      ) : (k == "default" ? var.table_name : k)
    )
  }
}