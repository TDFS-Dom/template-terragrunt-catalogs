locals {
  function_name = var.function_name_override != null ? var.function_name_override : "${var.name_prefix}-${var.function_name}"
  
  # Prepare environment variables
  environment_variables = var.environment_variables != null ? {
    variables = var.environment_variables
  } : null
  
  # Lambda package configuration
  package_type = var.package_type
  
  # VPC configuration
  vpc_config = var.vpc_subnet_ids != null && var.vpc_security_group_ids != null ? {
    subnet_ids         = var.vpc_subnet_ids
    security_group_ids = var.vpc_security_group_ids
  } : null
  
  # Dead letter configuration
  dead_letter_config = var.dead_letter_target_arn != null ? {
    target_arn = var.dead_letter_target_arn
  } : null
  
  # Tracing configuration
  tracing_config = var.tracing_mode != null ? {
    mode = var.tracing_mode
  } : null
}

resource "aws_lambda_function" "this" {
  count = var.create_function ? 1 : 0
  
  function_name                  = local.function_name
  role                          = var.create_role ? aws_iam_role.lambda_execution[0].arn : var.lambda_role_arn
  handler                       = var.package_type == "Zip" ? var.handler : null
  source_code_hash              = var.source_code_hash
  runtime                       = var.package_type == "Zip" ? var.runtime : null
  timeout                       = var.timeout
  memory_size                   = var.memory_size
  publish                       = var.publish
  reserved_concurrent_executions = var.reserved_concurrent_executions
  package_type                  = var.package_type
  architectures                 = var.architectures
  
  # Code configuration
  filename         = var.package_type == "Zip" && var.filename != null ? var.filename : null
  s3_bucket        = var.package_type == "Zip" && var.s3_bucket != null ? var.s3_bucket : null
  s3_key           = var.package_type == "Zip" && var.s3_key != null ? var.s3_key : null
  s3_object_version = var.package_type == "Zip" && var.s3_object_version != null ? var.s3_object_version : null
  image_uri        = var.package_type == "Image" ? var.image_uri : null
  
  # Optional configurations
  description = var.description
  kms_key_arn = var.kms_key_arn
  layers      = var.layers
  
  dynamic "environment" {
    for_each = local.environment_variables != null ? [local.environment_variables] : []
    content {
      variables = environment.value.variables
    }
  }
  
  dynamic "vpc_config" {
    for_each = local.vpc_config != null ? [local.vpc_config] : []
    content {
      subnet_ids         = vpc_config.value.subnet_ids
      security_group_ids = vpc_config.value.security_group_ids
    }
  }
  
  dynamic "dead_letter_config" {
    for_each = local.dead_letter_config != null ? [local.dead_letter_config] : []
    content {
      target_arn = dead_letter_config.value.target_arn
    }
  }
  
  dynamic "tracing_config" {
    for_each = local.tracing_config != null ? [local.tracing_config] : []
    content {
      mode = tracing_config.value.mode
    }
  }
  
  dynamic "image_config" {
    for_each = var.package_type == "Image" && var.image_config != null ? [var.image_config] : []
    content {
      command           = try(image_config.value.command, null)
      entry_point       = try(image_config.value.entry_point, null)
      working_directory = try(image_config.value.working_directory, null)
    }
  }
  
  tags = merge(var.tags, var.function_tags)
  
  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy_attachment.lambda_vpc,
    aws_cloudwatch_log_group.lambda,
  ]
}

# IAM Role for Lambda execution
resource "aws_iam_role" "lambda_execution" {
  count = var.create_function && var.create_role ? 1 : 0
  
  name = "${local.function_name}-execution-role"
  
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
  
  tags = var.tags
}

# Basic execution policy attachment
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  count = var.create_function && var.create_role ? 1 : 0
  
  role       = aws_iam_role.lambda_execution[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# VPC execution policy attachment (if VPC is configured)
resource "aws_iam_role_policy_attachment" "lambda_vpc" {
  count = var.create_function && var.create_role && local.vpc_config != null ? 1 : 0
  
  role       = aws_iam_role.lambda_execution[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# CloudWatch Logs policy attachment
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  count = var.create_function && var.create_role && var.create_log_group ? 1 : 0
  
  role       = aws_iam_role.lambda_execution[0].name
  policy_arn = aws_iam_policy.lambda_logging[0].arn
}

# CloudWatch Logs policy
resource "aws_iam_policy" "lambda_logging" {
  count = var.create_function && var.create_role && var.create_log_group ? 1 : 0
  
  name        = "${local.function_name}-logging"
  path        = "/"
  description = "IAM policy for logging from a lambda"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Additional IAM policies
resource "aws_iam_role_policy_attachment" "lambda_additional_policies" {
  count = var.create_function && var.create_role ? length(var.additional_policy_arns) : 0
  
  role       = aws_iam_role.lambda_execution[0].name
  policy_arn = var.additional_policy_arns[count.index]
}

# Custom inline policy
resource "aws_iam_role_policy" "lambda_custom_policy" {
  count = var.create_function && var.create_role && var.custom_policy != null ? 1 : 0
  
  name = "${local.function_name}-custom-policy"
  role = aws_iam_role.lambda_execution[0].id
  
  policy = var.custom_policy
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "lambda" {
  count = var.create_function && var.create_log_group ? 1 : 0
  
  name              = "/aws/lambda/${local.function_name}"
  retention_in_days = var.log_retention_in_days
  kms_key_id        = var.log_kms_key_id
  
  tags = var.tags
}

# Lambda permission for API Gateway
resource "aws_lambda_permission" "api_gateway" {
  count = var.create_function && var.allow_api_gateway_invoke ? 1 : 0
  
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[0].function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = var.api_gateway_source_arn != null ? var.api_gateway_source_arn : "*"
}

# Lambda permission for S3
resource "aws_lambda_permission" "s3" {
  count = var.create_function && var.allow_s3_invoke ? 1 : 0
  
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[0].function_name
  principal     = "s3.amazonaws.com"
  source_arn    = var.s3_source_arn != null ? var.s3_source_arn : "*"
}

# Lambda permission for CloudWatch Events
resource "aws_lambda_permission" "cloudwatch_events" {
  count = var.create_function && var.allow_cloudwatch_events_invoke ? 1 : 0
  
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[0].function_name
  principal     = "events.amazonaws.com"
  source_arn    = var.cloudwatch_events_source_arn
}

# Lambda Alias
resource "aws_lambda_alias" "this" {
  count = var.create_function && var.create_alias ? 1 : 0
  
  name             = var.alias_name
  description      = var.alias_description
  function_name    = aws_lambda_function.this[0].function_name
  function_version = var.alias_function_version != null ? var.alias_function_version : aws_lambda_function.this[0].version
  
  dynamic "routing_config" {
    for_each = var.alias_routing_additional_version_weights != null ? [1] : []
    content {
      additional_version_weights = var.alias_routing_additional_version_weights
    }
  }
}