output "user_pool_ids" {
  value = {
    for k, v in aws_cognito_user_pool.this : k => v.id
  }
}

output "client_ids" {
  value = {
    for k, v in aws_cognito_user_pool_client.this : k => v.id
  }
}

output "client_secrets" {
  sensitive = true
  value = {
    for k, v in aws_cognito_user_pool_client.this : k => v.client_secret
  }
}


# outputs.tf (update your existing outputs to include secrets manager info)
output "secrets_manager_secret_name" {
  description = "The name of the AWS Secrets Manager secret containing Cognito credentials"
  value       = aws_secretsmanager_secret.cognito_credentials.name
}

output "secrets_manager_secret_arn" {
  description = "The ARN of the AWS Secrets Manager secret containing Cognito credentials"
  value       = aws_secretsmanager_secret.cognito_credentials.arn
}

# Lambda Trigger Outputs
output "lambda_function_arns" {
  description = "ARNs of the Lambda functions created for Cognito triggers"
  value = var.enable_lambda_triggers ? {
    for k, v in aws_lambda_function.cognito_triggers : k => v.arn
  } : {}
}

output "lambda_function_names" {
  description = "Names of the Lambda functions created for Cognito triggers"
  value = var.enable_lambda_triggers ? {
    for k, v in aws_lambda_function.cognito_triggers : k => v.function_name
  } : {}
}

output "lambda_role_arns" {
  description = "ARNs of the IAM roles created for Lambda triggers"
  value = var.enable_lambda_triggers ? {
    for k, v in aws_iam_role.lambda_cognito_trigger : k => v.arn
  } : {}
}

output "lambda_log_group_names" {
  description = "Names of the CloudWatch log groups for Lambda triggers"
  value = var.enable_lambda_triggers ? {
    for k, v in aws_cloudwatch_log_group.lambda_triggers : k => v.name
  } : {}
}

output "enabled_lambda_triggers" {
  description = "Map of user pools and their enabled Lambda triggers"
  value = var.enable_lambda_triggers ? local.enabled_triggers : {}
}

# VPC and Security Group Outputs
output "lambda_vpc_id" {
  description = "VPC ID used for Lambda functions (auto-detected or provided)"
  value = var.enable_lambda_triggers ? local.vpc_id : null
}

output "lambda_subnet_ids" {
  description = "Subnet IDs used for Lambda functions (auto-detected or provided)"
  value = var.enable_lambda_triggers ? local.subnet_ids : []
}

output "lambda_security_group_ids" {
  description = "Security Group IDs used for Lambda functions (auto-created or provided)"
  value = var.enable_lambda_triggers ? local.security_group_ids : []
}

output "lambda_security_group_id" {
  description = "Auto-created security group ID for Lambda functions (if created)"
  value = var.enable_lambda_triggers && var.create_lambda_security_group ? aws_security_group.cognito_lambda[0].id : null
}
