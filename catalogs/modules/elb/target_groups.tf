resource "random_id" "target_group" {
  for_each = var.create_elb ? var.target_groups : {}
  keepers = {
    name             = each.value.name
    port             = each.value.backend_port
    protocol         = each.value.backend_protocol
    target_type      = each.value.target_type
    protocol_version = each.value.protocol_version
    vpc_id           = var.vpc_id
  }
  byte_length = 4
}

resource "aws_lb_target_group" "main" {
  for_each = var.create_elb ? var.target_groups : {}

  name = trim(substr(format("%s-%s", random_id.target_group[each.key].keepers.name, random_id.target_group[each.key].hex), 0, 31), "-")

  vpc_id           = random_id.target_group[each.key].keepers.vpc_id
  port             = random_id.target_group[each.key].keepers.port
  protocol         = random_id.target_group[each.key].keepers.protocol != null ? upper(random_id.target_group[each.key].keepers.protocol) : null
  protocol_version = random_id.target_group[each.key].keepers.protocol_version != null ? upper(random_id.target_group[each.key].keepers.protocol_version) : null
  target_type      = random_id.target_group[each.key].keepers.target_type

  deregistration_delay               = each.value.deregistration_delay
  slow_start                         = each.value.slow_start
  proxy_protocol_v2                  = each.value.proxy_protocol_v2
  lambda_multi_value_headers_enabled = each.value.lambda_multi_value_headers_enabled
  load_balancing_algorithm_type      = each.value.load_balancing_algorithm_type
  preserve_client_ip                 = each.value.preserve_client_ip

  dynamic "health_check" {
    for_each = each.value.health_check == null ? [] : [each.value.health_check]

    content {
      enabled             = health_check.value.enabled
      interval            = health_check.value.interval
      path                = health_check.value.path
      port                = health_check.value.port
      healthy_threshold   = health_check.value.healthy_threshold
      unhealthy_threshold = health_check.value.unhealthy_threshold
      timeout             = health_check.value.timeout
      protocol            = health_check.value.protocol
      matcher             = health_check.value.matcher
    }
  }

  dynamic "stickiness" {
    for_each = each.value.stickiness == null ? [] : [each.value.stickiness]

    content {
      enabled         = stickiness.value.enabled
      cookie_duration = stickiness.value.cookie_duration
      type            = stickiness.value.type
      cookie_name     = stickiness.value.cookie_name
    }
  }

  tags = merge(
    var.additional_tags,
    {
      "Name" = coalesce(substr(format("%s-%s", random_id.target_group[each.key].keepers.name, random_id.target_group[each.key].hex), 0, 31), each.key)
    },
  )

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lb_target_group_attachment" "this" {
  for_each = var.create_elb && local.target_group_attachments != null ? local.target_group_attachments : {}

  target_group_arn  = aws_lb_target_group.main[each.value.tg_index].arn
  target_id         = each.value.target_id
  port              = each.value.port
  availability_zone = each.value.availability_zone
}
