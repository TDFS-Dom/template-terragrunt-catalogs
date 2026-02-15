# Lambda Function Outputs
output "lambda_function_arn" {
  description = "The Amazon Resource Name (ARN) identifying your Lambda Function"
  value       = try(aws_lambda_function.this[0].arn, null)
}

output "lambda_function_name" {
  description = "The name of the Lambda Function"
  value       = try(aws_lambda_function.this[0].function_name, null)
}

output "lambda_function_qualified_arn" {
  description = "The Amazon Resource Name (ARN) identifying your Lambda Function Version"
  value       = try(aws_lambda_function.this[0].qualified_arn, null)
}

output "lambda_function_version" {
  description = "Latest published version of your Lambda Function"
  value       = try(aws_lambda_function.this[0].version, null)
}

output "lambda_function_last_modified" {
  description = "The date this resource was last modified"
  value       = try(aws_lambda_function.this[0].last_modified, null)
}

output "lambda_function_kms_key_arn" {
  description = "The ARN of the KMS Key used to encrypt your Lambda Function's environment variables"
  value       = try(aws_lambda_function.this[0].kms_key_arn, null)
}

output "lambda_function_source_code_hash" {
  description = "Base64-encoded representation of raw SHA-256 sum of the zip file"
  value       = try(aws_lambda_function.this[0].source_code_hash, null)
}

output "lambda_function_source_code_size" {
  description = "The size in bytes of the function .zip file"
  value       = try(aws_lambda_function.this[0].source_code_size, null)
}

output "lambda_function_code_sha256" {
  description = "SHA256 hash of the Lambda function source code"
  value       = try(aws_lambda_function.this[0].code_sha256, null)
}

output "lambda_function_invoke_arn" {
  description = "The Invoke ARN of the Lambda Function"
  value       = try(aws_lambda_function.this[0].invoke_arn, null)
}

# IAM Role Outputs
output "lambda_role_arn" {
  description = "The Amazon Resource Name (ARN) of the IAM role used by Lambda Function"
  value       = var.create_role ? try(aws_iam_role.lambda_execution[0].arn, null) : var.lambda_role_arn
}

output "lambda_role_name" {
  description = "The name of the IAM role used by Lambda Function"
  value       = try(aws_iam_role.lambda_execution[0].name, null)
}

output "lambda_role_unique_id" {
  description = "The unique ID of the IAM role used by Lambda Function"
  value       = try(aws_iam_role.lambda_execution[0].unique_id, null)
}

# CloudWatch Log Group Outputs
output "lambda_cloudwatch_log_group_arn" {
  description = "The Amazon Resource Name (ARN) specifying the log group"
  value       = try(aws_cloudwatch_log_group.lambda[0].arn, null)
}

output "lambda_cloudwatch_log_group_name" {
  description = "The name of the log group"
  value       = try(aws_cloudwatch_log_group.lambda[0].name, null)
}

# Lambda Alias Outputs
output "lambda_alias_arn" {
  description = "The Amazon Resource Name (ARN) identifying the Lambda Function Alias"
  value       = try(aws_lambda_alias.this[0].arn, null)
}

output "lambda_alias_name" {
  description = "The name of the Lambda Function Alias"
  value       = try(aws_lambda_alias.this[0].name, null)
}

output "lambda_alias_description" {
  description = "The description of the Lambda Function Alias"
  value       = try(aws_lambda_alias.this[0].description, null)
}

output "lambda_alias_function_version" {
  description = "The function version the alias points to"
  value       = try(aws_lambda_alias.this[0].function_version, null)
}

output "lambda_alias_invoke_arn" {
  description = "The Invoke ARN of the Lambda Function Alias"
  value       = try(aws_lambda_alias.this[0].invoke_arn, null)
}