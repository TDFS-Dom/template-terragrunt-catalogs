output "table_names" {
  description = "Map of DynamoDB table names"
  value       = { for k, v in aws_dynamodb_table.dynamodb_table : k => v.id }
}

output "table_arns" {
  description = "Map of DynamoDB table ARNs"
  value       = { for k, v in aws_dynamodb_table.dynamodb_table : k => v.arn }
}

output "table_stream_arns" {
  description = "Map of DynamoDB table stream ARNs"
  value       = { for k, v in aws_dynamodb_table.dynamodb_table : k => v.stream_arn if v.stream_enabled }
}

output "table_stream_labels" {
  description = "Map of DynamoDB table stream labels"
  value       = { for k, v in aws_dynamodb_table.dynamodb_table : k => v.stream_label if v.stream_enabled }
}

# Legacy single table outputs for backward compatibility
output "table_name" {
  description = "Name of the DynamoDB table (legacy)"
  value       = try(aws_dynamodb_table.dynamodb_table["default"].id, "")
}

output "table_arn" {
  description = "ARN of the DynamoDB table (legacy)"
  value       = try(aws_dynamodb_table.dynamodb_table["default"].arn, "")
}

output "table_stream_arn" {
  description = "Stream ARN of the DynamoDB table (legacy)"
  value       = try(aws_dynamodb_table.dynamodb_table["default"].stream_arn, "")
}

output "table_stream_label" {
  description = "Stream label of the DynamoDB table (legacy)"
  value       = try(aws_dynamodb_table.dynamodb_table["default"].stream_label, "")
}

output "global_secondary_index_names" {
  description = "Map of Global Secondary Index names for each table"
  value = {
    for table_key, table in aws_dynamodb_table.dynamodb_table : table_key => [
      for gsi in try(table.global_secondary_index, []) : gsi.name
    ]
  }
}

output "local_secondary_index_names" {
  description = "Map of Local Secondary Index names for each table"
  value = {
    for table_key, table in aws_dynamodb_table.dynamodb_table : table_key => [
      for lsi in try(table.local_secondary_index, []) : lsi.name
    ]
  }
}

output "autoscaling_policies" {
  description = "Map of autoscaling policies for tables and indexes"
  value = {
    table_read_policies  = { for k, v in aws_appautoscaling_policy.table_read_policy : k => v.arn }
    table_write_policies = { for k, v in aws_appautoscaling_policy.table_write_policy : k => v.arn }
    gsi_read_policies    = { for k, v in aws_appautoscaling_policy.gsi_read_policy : k => v.arn }
    gsi_write_policies   = { for k, v in aws_appautoscaling_policy.gsi_write_policy : k => v.arn }
  }
}