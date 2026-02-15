locals {
  auth_flows = [
    "ALLOW_USER_PASSWORD_AUTH",
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_ADMIN_USER_PASSWORD_AUTH",
    "ALLOW_CUSTOM_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_ADMIN_USER_PASSWORD_AUTH",
    "ALLOW_USER_PASSWORD_AUTH"
  ]

  pool_types = {
    for k, v in var.user_pools : 
    k => upper(reverse(split("-", k))[0])
  }
  
  # Generate secret keys dynamically based on user pools
  cognito_secret_keys = {
    for pool_name, pool_type in local.pool_types : 
    lower(pool_type) => {
      user_pool_id  = replace(var.secret_key_patterns.user_pool_id, "{TYPE}", pool_type)
      client_id     = replace(var.secret_key_patterns.client_id, "{TYPE}", pool_type)
      client_secret = replace(var.secret_key_patterns.client_secret, "{TYPE}", pool_type)
    }
  }
  
  # Extract Cognito values from your existing resources
  cognito_values = {
    for k, v in aws_cognito_user_pool.this : 
    lower(reverse(split("-", k))[0]) => {
      user_pool_id   = v.id
      client_id      = aws_cognito_user_pool_client.this[k].id
      client_secret  = aws_cognito_user_pool_client.this[k].client_secret
    }
  }
  
  # Build the secrets map using the dynamically generated keys
  cognito_secrets = merge(
    {
      for type, keys in local.cognito_secret_keys : 
      keys.user_pool_id => try(local.cognito_values[type].user_pool_id, "")
    },
    {
      for type, keys in local.cognito_secret_keys : 
      keys.client_id => try(local.cognito_values[type].client_id, "")
    },
    {
      for type, keys in local.cognito_secret_keys : 
      keys.client_secret => try(local.cognito_values[type].client_secret, "")
    }
  )
}

resource "aws_cognito_user_pool" "this" {
  for_each = var.user_pools

  name                     = "${each.key}-user-pool"
  username_attributes      = each.value.username_attributes
  auto_verified_attributes = each.value.auto_verified_attributes

  dynamic "schema" {
    for_each = length(each.value.custom_attributes) > 0 ? toset(sort(each.value.custom_attributes)) : []
    content {
      name                = schema.value
      attribute_data_type = "String"
      mutable             = true
      required            = false
    }
  }

  # Apply SMS configuration only if phone_number is used
  dynamic "sms_configuration" {
    for_each = contains(each.value.auto_verified_attributes, "phone_number") ? [1] : []
    content {
      external_id = "cognito-sms-role"
      sns_caller_arn = aws_iam_role.cognito_sms_role.arn
    }
  }

  # Lambda Configuration for triggers
  dynamic "lambda_config" {
    for_each = var.enable_lambda_triggers && try(each.value.lambda_triggers, null) != null ? [1] : []
    content {
      create_auth_challenge          = try(each.value.lambda_triggers.create_auth_challenge, false) ? aws_lambda_function.cognito_triggers["${each.key}-create_auth_challenge"].arn : null
      custom_message                 = try(each.value.lambda_triggers.custom_message, false) ? aws_lambda_function.cognito_triggers["${each.key}-custom_message"].arn : null
      define_auth_challenge          = try(each.value.lambda_triggers.define_auth_challenge, false) ? aws_lambda_function.cognito_triggers["${each.key}-define_auth_challenge"].arn : null
      post_authentication            = try(each.value.lambda_triggers.post_authentication, false) ? aws_lambda_function.cognito_triggers["${each.key}-post_authentication"].arn : null
      post_confirmation              = try(each.value.lambda_triggers.post_confirmation, false) ? aws_lambda_function.cognito_triggers["${each.key}-post_confirmation"].arn : null
      pre_authentication             = try(each.value.lambda_triggers.pre_authentication, false) ? aws_lambda_function.cognito_triggers["${each.key}-pre_authentication"].arn : null
      pre_sign_up                    = try(each.value.lambda_triggers.pre_sign_up, false) ? aws_lambda_function.cognito_triggers["${each.key}-pre_sign_up"].arn : null
      pre_token_generation           = try(each.value.lambda_triggers.pre_token_generation, false) ? aws_lambda_function.cognito_triggers["${each.key}-pre_token_generation"].arn : null
      user_migration                 = try(each.value.lambda_triggers.user_migration, false) ? aws_lambda_function.cognito_triggers["${each.key}-user_migration"].arn : null
      verify_auth_challenge_response = try(each.value.lambda_triggers.verify_auth_challenge_response, false) ? aws_lambda_function.cognito_triggers["${each.key}-verify_auth_challenge_response"].arn : null
    }
  }

  tags = var.tags
  lifecycle {
    ignore_changes = [
      schema
    ]
  }
}

resource "aws_cognito_user_pool_client" "this" {
  for_each = aws_cognito_user_pool.this

  name                            = "${each.key}-client"
  user_pool_id                    = each.value.id
  explicit_auth_flows             = local.auth_flows
  generate_secret                 = true
  prevent_user_existence_errors   = "ENABLED"
  refresh_token_validity          = 14
  access_token_validity           = 24
  id_token_validity               = 24
  
  token_validity_units {
    refresh_token = "days"
    access_token  = "hours"
    id_token      = "hours"
  }
}



#####

resource "aws_iam_role" "cognito_sms_role" {
  name = var.cognito_sms_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "cognito-idp.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
  tags = var.tags
}

resource "aws_iam_role_policy" "cognito_sms_policy" {
  role = aws_iam_role.cognito_sms_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Action = [
        "sns:Publish"
      ],
      Resource = "*"
    }]
  })
}


###

# secrets_manager.tf
resource "aws_secretsmanager_secret" "cognito_credentials" {
  name        = var.secrets_manager_name
  description = var.secrets_manager_description
  
  tags = merge(
    var.tags,
    {
      Purpose = "Cognito Credentials Storage"
      ManagedBy = "Terraform"
    }
  )
}

resource "aws_secretsmanager_secret_version" "cognito_credentials" {
  secret_id     = aws_secretsmanager_secret.cognito_credentials.id
  secret_string = jsonencode(local.cognito_secrets)
  
  lifecycle {
    create_before_destroy = true
  }
}

