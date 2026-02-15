locals {
  elb_name = format("%s-%s", var.master_prefix, var.elb_name)
  access_logs = var.access_logs == null && var.create_s3 == false ? [] : var.access_logs != null && var.create_s3 ? [{
    bucket  = module.s3.s3_bucket_name
    prefix  = local.elb_name
    enabled = true
  }] : [var.access_logs]

  target_group_attachments = merge(flatten([
    for index, group in var.target_groups : [
      for k, targets in group : {
        for target_key, target in targets : join(".", [index, target_key]) => merge({ tg_index = index }, target)
      }
      if k == "targets"
    ]
  ])...)
  record_name             = var.record_name != null ? var.record_name : var.elb_name
  s3_bucket_full_name     = format("%s-%s-%s-%s", var.master_prefix, local.s3_bucket_name, data.aws_caller_identity.current.account_id, data.aws_region.current.region)
  enabled_s3              = var.create_elb && var.create_s3 && var.access_logs != null ? true : false
  create_security_group   = var.create_elb && var.load_balancer_type != "gateway" && var.create_security_group ? true : false
  s3_bucket_name          = var.s3_bucket_name != null ? var.s3_bucket_name : format("%s", var.elb_name)
  http_tcp_listeners      = { for k, v in var.http_tcp_listeners : k => v if var.create_elb }
  https_listeners         = { for k, v in var.https_listeners : k => v if var.create_elb }
  https_listener_rules    = { for k, v in var.https_listener_rules : k => v if var.create_elb }
  http_tcp_listener_rules = { for k, v in var.http_tcp_listener_rules : k => v if var.create_elb }
}
