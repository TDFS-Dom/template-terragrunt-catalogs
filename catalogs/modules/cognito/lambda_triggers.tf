# Lambda Triggers for Cognito User Pools

# Create a minimal empty Lambda function file
resource "local_file" "empty_lambda_py" {
  count = var.enable_lambda_triggers ? 1 : 0
  
  content = <<EOF
def lambda_handler(event, context):
    """
    Empty placeholder Lambda function.
    Deploy your actual code separately via CI/CD or other deployment methods.
    """
    return event
EOF
  
  filename = "${path.module}/empty_lambda.py"
}

# Create ZIP file for empty Lambda
data "archive_file" "empty_lambda" {
  count = var.enable_lambda_triggers ? 1 : 0
  
  type        = "zip"
  source_file = local_file.empty_lambda_py[0].filename
  output_path = "${path.module}/empty-lambda.zip"
  
  depends_on = [local_file.empty_lambda_py]
}

locals {
  # VPC and Subnet Logic  
  # Use VPC ID from dependency if available, otherwise from auto-detection
  vpc_id = var.lambda_config.vpc_id
  
  # Determine subnet IDs - use auto-detected if enabled and no explicit subnets provided
  subnet_ids = var.enable_lambda_triggers ? (
    length(var.lambda_config.vpc_subnet_ids) > 0 ? var.lambda_config.vpc_subnet_ids : (
      var.auto_detect_vpc ? data.aws_subnets.private[0].ids : []
    )
  ) : []
  
  # Determine security group IDs - use auto-created if enabled and no explicit security groups provided
  security_group_ids = var.enable_lambda_triggers ? (
    length(var.lambda_config.vpc_security_group_ids) > 0 ? var.lambda_config.vpc_security_group_ids : (
      var.create_lambda_security_group ? [aws_security_group.cognito_lambda[0].id] : []
    )
  ) : []
  
  # Create a map of enabled lambda triggers per user pool
  enabled_triggers = {
    for pool_name, pool_config in var.user_pools : pool_name => {
      for trigger_name, enabled in try(pool_config.lambda_triggers, {}) :
      trigger_name => enabled if enabled == true
    } if var.enable_lambda_triggers
  }
  
  # Flatten the structure for creating Lambda functions
  lambda_functions_to_create = merge([
    for pool_name, triggers in local.enabled_triggers : {
      for trigger_name, _ in triggers :
      "${pool_name}-${trigger_name}" => {
        pool_name    = pool_name
        trigger_name = trigger_name
        function_name = "${pool_name}-${trigger_name}"
      }
    }
  ]...)
}

# IAM Role for Lambda Execution (VPC-enabled)
resource "aws_iam_role" "lambda_cognito_trigger" {
  for_each = var.enable_lambda_triggers ? toset(keys(var.user_pools)) : toset([])
  
  name = "${each.key}-cognito-lambda-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
  
  tags = merge(var.tags, {
    Purpose = "Cognito Lambda Triggers"
    UserPool = each.key
  })
}

# Basic Lambda execution policy
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  for_each = aws_iam_role.lambda_cognito_trigger
  
  role       = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# VPC execution policy (required for VPC-enabled Lambda)
resource "aws_iam_role_policy_attachment" "lambda_vpc_execution" {
  for_each = aws_iam_role.lambda_cognito_trigger
  
  role       = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# Additional policy attachments
resource "aws_iam_role_policy_attachment" "lambda_additional_policies" {
  for_each = {
    for combo in flatten([
      for role_key, role in aws_iam_role.lambda_cognito_trigger : [
        for idx, policy_arn in var.lambda_config.additional_policy_arns : {
          key = "${role_key}-${idx}"
          role_name = role.name
          policy_arn = policy_arn
        }
      ]
    ]) : combo.key => combo
  }
  
  role       = each.value.role_name
  policy_arn = each.value.policy_arn
}

# Custom IAM policy for Cognito access - using wildcard to avoid circular dependency
resource "aws_iam_role_policy" "lambda_cognito_policy" {
  for_each = aws_iam_role.lambda_cognito_trigger
  
  name = "${each.key}-cognito-access"
  role = each.value.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cognito-idp:AdminGetUser",
          "cognito-idp:AdminCreateUser",
          "cognito-idp:AdminDeleteUser",
          "cognito-idp:AdminUpdateUserAttributes",
          "cognito-idp:AdminSetUserPassword",
          "cognito-idp:ListUsers"
        ]
        Resource = "arn:aws:cognito-idp:*:*:userpool/*"
      },
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = "*"
      }
    ]
  })
}

# CloudWatch Log Groups for Lambda functions
resource "aws_cloudwatch_log_group" "lambda_triggers" {
  for_each = local.lambda_functions_to_create
  
  name              = "/aws/lambda/${each.value.function_name}"
  retention_in_days = var.lambda_config.log_retention_in_days
  
  tags = merge(var.tags, {
    UserPool = each.value.pool_name
    TriggerType = each.value.trigger_name
  })
}

# Lambda Functions for Cognito Triggers
resource "aws_lambda_function" "cognito_triggers" {
  for_each = local.lambda_functions_to_create
  
  function_name = each.value.function_name
  role         = aws_iam_role.lambda_cognito_trigger[each.value.pool_name].arn
  
  # Blank Lambda function - user will deploy code separately
  # Using minimal inline code to create functional Lambda
  filename      = data.archive_file.empty_lambda[0].output_path
  source_code_hash = data.archive_file.empty_lambda[0].output_base64sha256
  
  # Runtime configuration  
  handler     = "empty_lambda.lambda_handler"
  runtime     = var.lambda_config.runtime
  timeout     = var.lambda_config.timeout
  memory_size = var.lambda_config.memory_size
  
  # VPC Configuration (required) - use auto-detected or explicitly provided
  dynamic "vpc_config" {
    for_each = length(local.subnet_ids) > 0 && length(local.security_group_ids) > 0 ? [1] : []
    content {
      subnet_ids         = local.subnet_ids
      security_group_ids = local.security_group_ids
    }
  }
  
  # Environment variables - removed USER_POOL_ID to avoid circular dependency
  environment {
    variables = merge(
      var.lambda_config.environment_variables,
      try(var.lambda_trigger_configs[each.value.trigger_name].environment_variables, {}),
      {
        TRIGGER_TYPE = each.value.trigger_name
        POOL_NAME    = each.value.pool_name
      }
    )
  }
  
  description = try(var.lambda_trigger_configs[each.value.trigger_name].description, "Cognito ${title(replace(each.value.trigger_name, "_", " "))} trigger")
  
  tags = merge(var.tags, {
    UserPool = each.value.pool_name
    TriggerType = each.value.trigger_name
    Purpose = "Cognito Lambda Trigger"
  })
  
  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic_execution,
    aws_iam_role_policy_attachment.lambda_vpc_execution,
    aws_cloudwatch_log_group.lambda_triggers
  ]
}

# Lambda Permissions for Cognito to invoke the functions
resource "aws_lambda_permission" "cognito_invoke" {
  for_each = local.lambda_functions_to_create
  
  statement_id  = "AllowCognitoInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cognito_triggers[each.key].function_name
  principal     = "cognito-idp.amazonaws.com"
  source_arn    = aws_cognito_user_pool.this[each.value.pool_name].arn
}