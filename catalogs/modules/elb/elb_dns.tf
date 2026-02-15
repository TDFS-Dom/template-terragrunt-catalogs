resource "aws_route53_record" "lb_dns" {
  count   = var.create_elb && var.create_dns ? 1 : 0
  zone_id = try(var.dns_zone_id, "")
  name    = local.record_name
  type    = "A"

  alias {
    name                   = aws_lb.this[0].dns_name
    zone_id                = aws_lb.this[0].zone_id
    evaluate_target_health = false
  }
  depends_on = [
    aws_lb.this
  ]
}
