resource "aws_lb_listener" "elb_http_tcp" {
  for_each = local.http_tcp_listeners

  load_balancer_arn = aws_lb.this[0].arn

  port     = var.load_balancer_type == "gateway" ? null : each.value.port
  protocol = var.load_balancer_type == "gateway" ? null : each.value.protocol

  dynamic "default_action" {
    for_each = [each.value]

    # Defaults to forward action if action_type not specified
    content {
      type             = default_action.value.action_type
      target_group_arn = contains([null, "", "forward"], default_action.value.action_type) ? aws_lb_target_group.main[coalesce(default_action.value.target_group_key, each.key)].id : null

      dynamic "redirect" {
        for_each = default_action.value.action_type == "redirect" && default_action.value.redirect != null ? [default_action.value.redirect] : []
        content {
          path        = redirect.value.path
          host        = redirect.value.host
          port        = redirect.value.port
          protocol    = redirect.value.protocol
          query       = redirect.value.query
          status_code = redirect.value.status_code
        }
      }

      dynamic "fixed_response" {
        for_each = default_action.value.action_type == "fixed-response" && default_action.value.fixed_response != null ? [default_action.value.fixed_response] : []

        content {
          content_type = fixed_response.value.content_type
          message_body = fixed_response.value.message_body
          status_code  = fixed_response.value.status_code
        }
      }
    }
  }

  tags = merge(
    each.value.tags,
    var.additional_tags,
    var.listener_tags
  )
}

resource "aws_lb_listener" "elb_https" {
  for_each = local.https_listeners

  load_balancer_arn = aws_lb.this[0].arn

  port            = each.value.port
  protocol        = each.value.protocol
  certificate_arn = each.value.certificate_arn
  ssl_policy      = each.value.ssl_policy
  alpn_policy     = each.value.alpn_policy

  dynamic "default_action" {
    for_each = [each.value]

    # Defaults to forward action if action_type not specified
    content {
      type             = default_action.value.action_type
      target_group_arn = contains([null, "", "forward"], default_action.value.action_type) ? aws_lb_target_group.main[coalesce(default_action.value.target_group_key, each.key)].id : null

      dynamic "redirect" {
        for_each = default_action.value.action_type == "redirect" && default_action.value.redirect != null ? [default_action.value.redirect] : []

        content {
          path        = redirect.value.path
          host        = redirect.value.host
          port        = redirect.value.port
          protocol    = redirect.value.protocol
          query       = redirect.value.query
          status_code = redirect.value.status_code
        }
      }

      dynamic "fixed_response" {
        for_each = default_action.value.action_type == "fixed-response" && default_action.value.fixed_response != null ? [default_action.value.fixed_response] : []

        content {
          content_type = fixed_response.value.content_type
          message_body = fixed_response.value.message_body
          status_code  = fixed_response.value.status_code
        }
      }

      # Authentication actions only available with HTTPS listeners
      dynamic "authenticate_cognito" {
        for_each = default_action.value.action_type == "authenticate-cognito" && default_action.value.authenticate_cognito != null ? [default_action.value.authenticate_cognito] : []

        content {
          # Max 10 extra params
          authentication_request_extra_params = lookup(authenticate_cognito.value, "authentication_request_extra_params", null)
          on_unauthenticated_request          = lookup(authenticate_cognito.value, "on_authenticated_request", null)
          scope                               = lookup(authenticate_cognito.value, "scope", null)
          session_cookie_name                 = lookup(authenticate_cognito.value, "session_cookie_name", null)
          session_timeout                     = lookup(authenticate_cognito.value, "session_timeout", null)
          user_pool_arn                       = authenticate_cognito.value["user_pool_arn"]
          user_pool_client_id                 = authenticate_cognito.value["user_pool_client_id"]
          user_pool_domain                    = authenticate_cognito.value["user_pool_domain"]
        }
      }

      dynamic "authenticate_oidc" {
        for_each = default_action.value.action_type == "authenticate-oidc" && default_action.value.authenticate_oidc != null ? [default_action.value.authenticate_oidc] : []

        content {
          # Max 10 extra params
          authentication_request_extra_params = lookup(authenticate_oidc.value, "authentication_request_extra_params", null)
          authorization_endpoint              = authenticate_oidc.value["authorization_endpoint"]
          client_id                           = authenticate_oidc.value["client_id"]
          client_secret                       = authenticate_oidc.value["client_secret"]
          issuer                              = authenticate_oidc.value["issuer"]
          on_unauthenticated_request          = lookup(authenticate_oidc.value, "on_unauthenticated_request", null)
          scope                               = lookup(authenticate_oidc.value, "scope", null)
          session_cookie_name                 = lookup(authenticate_oidc.value, "session_cookie_name", null)
          session_timeout                     = lookup(authenticate_oidc.value, "session_timeout", null)
          token_endpoint                      = authenticate_oidc.value["token_endpoint"]
          user_info_endpoint                  = authenticate_oidc.value["user_info_endpoint"]
        }
      }
    }
  }

  dynamic "default_action" {
    for_each = contains(["authenticate-oidc", "authenticate-cognito"], each.value.action_type) ? [each.value] : []
    content {
      type             = "forward"
      target_group_arn = aws_lb_target_group.main[coalesce(default_action.value.target_group_key, each.key)].id
    }
  }

  tags = merge(
    each.value.tags,
    var.additional_tags,
    var.listener_tags
  )
}
