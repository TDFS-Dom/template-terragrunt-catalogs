output "lb_id" {
  description = "The ID and ARN of the load balancer we created."
  value       = try(aws_lb.this[0].id, "")
}

output "lb_arn" {
  description = "The ID and ARN of the load balancer we created."
  value       = try(aws_lb.this[0].arn, "")
}

output "lb_dns_name" {
  description = "The DNS name of the load balancer."
  value       = try(aws_lb.this[0].dns_name, "")
}

output "lb_arn_suffix" {
  description = "ARN suffix of our load balancer - can be used with CloudWatch."
  value       = try(aws_lb.this[0].arn_suffix, "")
}

output "lb_zone_id" {
  description = "The zone_id of the load balancer to assist with creating DNS records."
  value       = try(aws_lb.this[0].zone_id, "")
}

output "lb_ips" {
  description = "The IPs load balancer we created."
  value       = try(data.dns_a_record_set.elb[0].addrs)
}

output "http_tcp_listener_arns" {
  description = "The ARN of the TCP and HTTP load balancer listeners created."
  value = {
    for k, v in aws_lb_listener.elb_http_tcp : k => v.arn
  }
}

output "http_tcp_listener_ids" {
  description = "The IDs of the TCP and HTTP load balancer listeners created."
  value = {
    for k, v in aws_lb_listener.elb_http_tcp : k => v.id
  }
}

output "https_listener_arns" {
  description = "The ARNs of the HTTPS load balancer listeners created."
  value = {
    for k, v in aws_lb_listener.elb_https : k => v.arn
  }
}

output "https_listener_ids" {
  description = "The IDs of the load balancer listeners created."
  value = {
    for k, v in aws_lb_listener.elb_https : k => v.id
  }
}

output "target_group_arns" {
  description = "ARNs of the target groups. Useful for passing to your Auto Scaling group."
  value = {
    for k, v in aws_lb_target_group.main : k => v.arn
  }
}

output "target_group_arn_suffixes" {
  description = "ARN suffixes of our target groups - can be used with CloudWatch."
  value = {
    for k, v in aws_lb_target_group.main : k => v.arn_suffix
  }
}

output "target_group_names" {
  description = "Name of the target group. Useful for passing to your CodeDeploy Deployment Group."
  value = {
    for k, v in aws_lb_target_group.main : k => v.name
  }
}

output "target_group_attachments" {
  description = "ARNs of the target group attachment IDs."
  value = {
    for k, v in aws_lb_target_group_attachment.this : k => v.id
  }
}

output "security_group_id" {
  description = "ID of the security group"
  value       = { for k, v in aws_security_group.security_group : k => v.id }
}
