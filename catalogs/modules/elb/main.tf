resource "aws_lb" "this" {
  count = var.create_elb ? 1 : 0

  name = local.elb_name

  load_balancer_type = var.load_balancer_type
  internal           = var.internal
  security_groups    = compact(concat(var.vpc_security_group_ids, [for k, v in aws_security_group.security_group : v.id]))
  subnets            = length(var.subnets) > 0 && length(var.subnet_mapping) == 0 ? var.subnets : try(tolist(data.aws_subnets.selected[0].ids), null)

  idle_timeout                                = var.idle_timeout
  enable_cross_zone_load_balancing            = var.enable_cross_zone_load_balancing
  enable_deletion_protection                  = var.enable_deletion_protection
  enable_http2                                = var.enable_http2
  ip_address_type                             = var.ip_address_type
  drop_invalid_header_fields                  = var.drop_invalid_header_fields
  enable_waf_fail_open                        = var.enable_waf_fail_open
  desync_mitigation_mode                      = var.desync_mitigation_mode
  preserve_host_header                        = var.preserve_host_header
  xff_header_processing_mode                  = var.xff_header_processing_mode
  enable_tls_version_and_cipher_suite_headers = var.enable_tls_version_and_cipher_suite_headers
  enable_xff_client_port                      = var.enable_xff_client_port

  dynamic "access_logs" {
    for_each = local.access_logs

    content {
      enabled = access_logs.value.enabled
      bucket  = access_logs.value.bucket
      prefix  = access_logs.value.prefix
    }
  }

  dynamic "subnet_mapping" {
    for_each = var.subnet_mapping

    content {
      subnet_id            = subnet_mapping.value.subnet_id
      allocation_id        = subnet_mapping.value.allocation_id
      private_ipv4_address = subnet_mapping.value.private_ipv4_address
      ipv6_address         = subnet_mapping.value.ipv6_address
    }
  }

  tags = merge(
    var.additional_tags,
    var.load_balancer_tags,
    {
      Name = local.elb_name
    },
  )

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}

resource "aws_lb_listener_certificate" "https_listener" {
  count = var.create_elb ? length(var.extra_ssl_certs) : 0

  listener_arn    = aws_lb_listener.elb_https[var.extra_ssl_certs[count.index]["https_listener_index"]].arn
  certificate_arn = var.extra_ssl_certs[count.index]["certificate_arn"]
}

