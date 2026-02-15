resource "aws_dynamodb_table" "dynamodb_table" {
  for_each         = local.create_dynamodb ? local.effective_tables : {}
  name             = local.table_names[each.key]
  billing_mode     = each.value.billing_mode
  hash_key         = each.value.hash_key
  range_key        = each.value.range_key
  read_capacity    = each.value.billing_mode == "PROVISIONED" ? each.value.read_capacity : null
  write_capacity   = each.value.billing_mode == "PROVISIONED" ? each.value.write_capacity : null
  stream_enabled   = each.value.stream_enabled
  stream_view_type = each.value.stream_enabled ? each.value.stream_view_type : null
  table_class      = each.value.table_class

  dynamic "attribute" {
    for_each = each.value.attributes
    content {
      name = attribute.value.name
      type = attribute.value.type
    }
  }

  dynamic "local_secondary_index" {
    for_each = each.value.local_secondary_indexes
    content {
      name               = local_secondary_index.value.name
      range_key          = local_secondary_index.value.range_key
      projection_type    = local_secondary_index.value.projection_type
      non_key_attributes = local_secondary_index.value.non_key_attributes
    }
  }

  dynamic "global_secondary_index" {
    for_each = each.value.global_secondary_indexes
    content {
      name            = global_secondary_index.value.name
      hash_key        = global_secondary_index.value.hash_key
      range_key       = global_secondary_index.value.range_key
      projection_type = global_secondary_index.value.projection_type
      non_key_attributes = global_secondary_index.value.non_key_attributes
      read_capacity   = each.value.billing_mode == "PROVISIONED" ? global_secondary_index.value.read_capacity : null
      write_capacity  = each.value.billing_mode == "PROVISIONED" ? global_secondary_index.value.write_capacity : null
    }
  }

  dynamic "replica" {
    for_each = each.value.replicas
    content {
      region_name            = replica.value.region_name
      kms_key_arn           = replica.value.kms_key_arn
      propagate_tags        = replica.value.propagate_tags
      point_in_time_recovery = replica.value.point_in_time_recovery
    }
  }

  dynamic "ttl" {
    for_each = each.value.ttl != null ? [each.value.ttl] : []
    content {
      attribute_name = ttl.value.attribute_name
      enabled        = ttl.value.enabled
    }
  }

  dynamic "server_side_encryption" {
    for_each = each.value.server_side_encryption != null ? [each.value.server_side_encryption] : []
    content {
      enabled     = server_side_encryption.value.enabled
      kms_key_arn = server_side_encryption.value.kms_key_arn
    }
  }

  point_in_time_recovery {
    enabled = each.value.point_in_time_recovery
  }

  lifecycle {
    ignore_changes = [
      read_capacity,
      write_capacity,
    ]
  }

  tags = merge(
    var.tags,
    each.value.tags,
    {
      Name = local.table_names[each.key]
    }
  )

}

# Auto Scaling for DynamoDB Tables
resource "aws_appautoscaling_target" "table_read_target" {
  for_each = {
    for k, v in local.effective_tables : k => v
    if local.create_dynamodb && v.billing_mode == "PROVISIONED" && try(v.autoscaling.read != null, false)
  }

  max_capacity       = each.value.autoscaling.read.max_capacity
  min_capacity       = each.value.autoscaling.read.min_capacity
  resource_id        = "table/${aws_dynamodb_table.dynamodb_table[each.key].name}"
  scalable_dimension = "dynamodb:table:ReadCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_target" "table_write_target" {
  for_each = {
    for k, v in local.effective_tables : k => v
    if local.create_dynamodb && v.billing_mode == "PROVISIONED" && try(v.autoscaling.write != null, false)
  }

  max_capacity       = each.value.autoscaling.write.max_capacity
  min_capacity       = each.value.autoscaling.write.min_capacity
  resource_id        = "table/${aws_dynamodb_table.dynamodb_table[each.key].name}"
  scalable_dimension = "dynamodb:table:WriteCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "table_read_policy" {
  for_each = {
    for k, v in local.effective_tables : k => v
    if local.create_dynamodb && v.billing_mode == "PROVISIONED" && try(v.autoscaling.read != null, false)
  }

  name               = "${local.table_names[each.key]}-read-scaling-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.table_read_target[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.table_read_target[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.table_read_target[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBReadCapacityUtilization"
    }
    target_value = each.value.autoscaling.read.target_value
  }
}

resource "aws_appautoscaling_policy" "table_write_policy" {
  for_each = {
    for k, v in local.effective_tables : k => v
    if local.create_dynamodb && v.billing_mode == "PROVISIONED" && try(v.autoscaling.write != null, false)
  }

  name               = "${local.table_names[each.key]}-write-scaling-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.table_write_target[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.table_write_target[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.table_write_target[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBWriteCapacityUtilization"
    }
    target_value = each.value.autoscaling.write.target_value
  }
}

# Auto Scaling for Global Secondary Indexes
locals {
  # Create a flat map of GSI autoscaling configurations
  gsi_read_autoscaling = {
    for key, config in flatten([
      for table_key, table_config in local.effective_tables : [
        for gsi_index, gsi_config in table_config.global_secondary_indexes : {
          key        = "${table_key}-gsi-${gsi_index}"
          table_name = local.table_names[table_key]
          gsi_name   = gsi_config.name
          autoscaling = gsi_config.autoscaling
        } if local.create_dynamodb && table_config.billing_mode == "PROVISIONED" && try(gsi_config.autoscaling.read != null, false)
      ]
    ]) : config.key => config
  }

  gsi_write_autoscaling = {
    for key, config in flatten([
      for table_key, table_config in local.effective_tables : [
        for gsi_index, gsi_config in table_config.global_secondary_indexes : {
          key        = "${table_key}-gsi-${gsi_index}"
          table_name = local.table_names[table_key]
          gsi_name   = gsi_config.name
          autoscaling = gsi_config.autoscaling
        } if local.create_dynamodb && table_config.billing_mode == "PROVISIONED" && try(gsi_config.autoscaling.write != null, false)
      ]
    ]) : config.key => config
  }
}

resource "aws_appautoscaling_target" "gsi_read_target" {
  for_each = local.gsi_read_autoscaling

  max_capacity       = each.value.autoscaling.read.max_capacity
  min_capacity       = each.value.autoscaling.read.min_capacity
  resource_id        = "table/${each.value.table_name}/index/${each.value.gsi_name}"
  scalable_dimension = "dynamodb:index:ReadCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_target" "gsi_write_target" {
  for_each = local.gsi_write_autoscaling

  max_capacity       = each.value.autoscaling.write.max_capacity
  min_capacity       = each.value.autoscaling.write.min_capacity
  resource_id        = "table/${each.value.table_name}/index/${each.value.gsi_name}"
  scalable_dimension = "dynamodb:index:WriteCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "gsi_read_policy" {
  for_each = local.gsi_read_autoscaling

  name               = "${each.value.table_name}-${each.value.gsi_name}-read-scaling-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.gsi_read_target[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.gsi_read_target[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.gsi_read_target[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBReadCapacityUtilization"
    }
    target_value = each.value.autoscaling.read.target_value
  }
}

resource "aws_appautoscaling_policy" "gsi_write_policy" {
  for_each = local.gsi_write_autoscaling

  name               = "${each.value.table_name}-${each.value.gsi_name}-write-scaling-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.gsi_write_target[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.gsi_write_target[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.gsi_write_target[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBWriteCapacityUtilization"
    }
    target_value = each.value.autoscaling.write.target_value
  }
}