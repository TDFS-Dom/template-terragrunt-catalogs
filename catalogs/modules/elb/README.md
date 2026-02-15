# AWS Application and Network Load Balancer (ALB & NLB) Terraform module

Terraform module which creates Application and Network Load Balancer resources on AWS.

## Usage
```hcl
module "network-loadbalance" {
  source             = "git@github.com:examplae/aws-loadbalance.git"
  master_prefix      = "dev"
  aws_region         = "ap-southeast-1"
  assume_role        = "arn:aws:iam::111122223333:role/AWSAFTExecution"
  elb_name           = "nlb-example"
  load_balancer_type = "network"
  internal           = true
  http_tcp_listeners = {
  p-22 = {
      port               = 22
      protocol           = "TCP"
      target_group_key   = "nlb-to-22""
    },
  p-21 = {
      port               = 21
      protocol           = "TCP"
      target_group_key = "nlb-to-21"
    }
  }

  target_groups = {
    "nlb-to-22" = {
      name             = "nlb-to-22"
      backend_protocol = "TCP"
      backend_port     = 22
      target_type      = "ip"
      targets = {
        proxy_ec2 = {
          target_id         = "192.168.1.1"
          port              = 22
        }
      }
    },
    "nlb-to-21" = {
      name             = "nlb-to-21"
      backend_protocol = "TCP"
      backend_port     = 21
      target_type      = "ip"
      targets = {
        proxy_ec2 = {
          target_id         = "192.168.2.2"
          port              = 21
          availability_zone = "all"
        }
      }
    }
  }
  vpc_id                           = "vpc-123456789"
  subnets                          = ["subnet-123456", "subnet-987654"]
  enable_cross_zone_load_balancing = true
  create_s3                        = true
  s3_bucket_name                   = "nlb-proxy"
}
```

```hcl
module "application-loadbalance" {
  source             = "git@github.com:examplae/aws-loadbalance.git"
  master_prefix      = "dev"
  aws_region         = "ap-southeast-1"
  elb_name           = "alb-example"
  internal           = true
  subnets            = ["subnet-123456", "subnet-987654"]
  vpc_id             = "vpc-123456789"

  http_tcp_listeners = {
   p-80 = {
      port        = 80
      protocol    = "HTTP"
      action_type = "redirect"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    },
  }

  target_groups = {
    "h1"= {
      name                 = "h1"
      backend_protocol     = "HTTP"
      backend_port         = 80
      target_type          = "instance"
      deregistration_delay = 10
      health_check = {
        enabled             = true
        interval            = 30
        path                = "/healthz"
        port                = "traffic-port"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 6
        protocol            = "HTTP"
        matcher             = "200-399"
      }
      protocol_version = "HTTP1"
      targets = {
        my_ec2 = {
          target_id = "i-123456789abcd"
          port      = 80
        }
      }
    }
  }
  http_tcp_listener_rules = {
    "1" = {
      http_tcp_listener_key = "p-80"
      priority                = 5000
      actions = [{
        type = "forward"
        target_groups = [
          {
            target_group_key = "h1"
          }
        ]
        stickiness = {
          enabled  = true
          duration = 3600
        }
      }]

      conditions = [{
        path_patterns = ["/*"]
      }]
    },
  }
  create_s3 = false
  }
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.1.0, <= 6.0.0 |
| <a name="requirement_dns"></a> [dns](#requirement\_dns) | ~> 3.3.2 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.5.1 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 5.1.0, <= 6.0.0 |
| <a name="provider_dns"></a> [dns](#provider\_dns) | ~> 3.3.2 |
| <a name="provider_random"></a> [random](#provider\_random) | ~> 3.5.1 |

## Resources

| Name | Type |
|------|------|
| [aws_lb.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb) | resource |
| [aws_lb_listener.elb_http_tcp](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_listener.elb_https](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_listener_certificate.https_listener](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener_certificate) | resource |
| [aws_lb_listener_rule.http_tcp_listener_rule](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener_rule) | resource |
| [aws_lb_listener_rule.https_listener_rule](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener_rule) | resource |
| [aws_lb_target_group.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group) | resource |
| [aws_lb_target_group_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group_attachment) | resource |
| [aws_route53_record.lb_dns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_security_group.security_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [random_id.target_group](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_elb_service_account.elb](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/elb_service_account) | data source |
| [aws_iam_policy_document.elb_logs_bucket_data](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |
| [aws_subnets.selected](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/subnets) | data source |
| [dns_a_record_set.elb](https://registry.terraform.io/providers/hashicorp/dns/latest/docs/data-sources/a_record_set) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_access_logs"></a> [access\_logs](#input\_access\_logs) | Map containing access logging configuration for load balancer. | <pre>object({<br>    enabled = optional(bool, true)<br>    bucket  = string<br>    prefix  = optional(string)<br>  })</pre> | `null` | no |
| <a name="input_additional_tags"></a> [additional\_tags](#input\_additional\_tags) | Tags to add to the load balancer resource. | `map(string)` | `{}` | no |
| <a name="input_assume_role"></a> [assume\_role](#input\_assume\_role) | AssumeRole to manage the resources within account that owns | `string` | `null` | no |
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | AWS Region name to deploy resources. | `string` | `"ap-southeast-1"` | no |
| <a name="input_create_dns"></a> [create\_dns](#input\_create\_dns) | A boolean flag to add record to route53 | `bool` | `false` | no |
| <a name="input_create_elb"></a> [create\_elb](#input\_create\_elb) | Controls if the Load Balancer should be created | `bool` | `true` | no |
| <a name="input_create_replication_role"></a> [create\_replication\_role](#input\_create\_replication\_role) | Flag to decide if create replication role or not | `bool` | `true` | no |
| <a name="input_create_s3"></a> [create\_s3](#input\_create\_s3) | A boolean flag to determine whether to create S3 bucket | `bool` | `false` | no |
| <a name="input_create_security_group"></a> [create\_security\_group](#input\_create\_security\_group) | A boolean flag to determine whether to create Security Group. | `bool` | `true` | no |
| <a name="input_desync_mitigation_mode"></a> [desync\_mitigation\_mode](#input\_desync\_mitigation\_mode) | Determines how the load balancer handles requests that might pose a security risk to an application due to HTTP desync. | `string` | `"defensive"` | no |
| <a name="input_dns_zone_id"></a> [dns\_zone\_id](#input\_dns\_zone\_id) | Route53 DNS Zone ID. | `string` | `null` | no |
| <a name="input_dns_zone_ttl"></a> [dns\_zone\_ttl](#input\_dns\_zone\_ttl) | The TTL of the record. | `number` | `60` | no |
| <a name="input_drop_invalid_header_fields"></a> [drop\_invalid\_header\_fields](#input\_drop\_invalid\_header\_fields) | Indicates whether invalid header fields are dropped in application load balancers. Defaults to false. | `bool` | `false` | no |
| <a name="input_elb_name"></a> [elb\_name](#input\_elb\_name) | The resource name and Name tag of the load balancer. | `string` | `null` | no |
| <a name="input_enable_cross_zone_load_balancing"></a> [enable\_cross\_zone\_load\_balancing](#input\_enable\_cross\_zone\_load\_balancing) | Indicates whether cross zone load balancing should be enabled in application load balancers. | `bool` | `false` | no |
| <a name="input_enable_deletion_protection"></a> [enable\_deletion\_protection](#input\_enable\_deletion\_protection) | If true, deletion of the load balancer will be disabled via the AWS API. This will prevent Terraform from deleting the load balancer. Defaults to false. | `bool` | `true` | no |
| <a name="input_enable_http2"></a> [enable\_http2](#input\_enable\_http2) | Indicates whether HTTP/2 is enabled in application load balancers. | `bool` | `true` | no |
| <a name="input_enable_replication"></a> [enable\_replication](#input\_enable\_replication) | A boolean flag to determine whether to enable S3 bucket replication | `bool` | `false` | no |
| <a name="input_enable_tls_version_and_cipher_suite_headers"></a> [enable\_tls\_version\_and\_cipher\_suite\_headers](#input\_enable\_tls\_version\_and\_cipher\_suite\_headers) | Indicates whether the two headers (x-amzn-tls-version and x-amzn-tls-cipher-suite), which contain information about the negotiated TLS version and cipher suite, are added to the client request before sending it to the target. | `bool` | `false` | no |
| <a name="input_enable_waf_fail_open"></a> [enable\_waf\_fail\_open](#input\_enable\_waf\_fail\_open) | Indicates whether to route requests to targets if lb fails to forward the request to AWS WAF | `bool` | `false` | no |
| <a name="input_enable_xff_client_port"></a> [enable\_xff\_client\_port](#input\_enable\_xff\_client\_port) | Indicates whether the X-Forwarded-For header should preserve the source port that the client used to connect to the load balancer in application load balancers. | `bool` | `true` | no |
| <a name="input_extra_ssl_certs"></a> [extra\_ssl\_certs](#input\_extra\_ssl\_certs) | A list of maps describing any extra SSL certificates to apply to the HTTPS listeners. Required key/values: certificate\_arn, https\_listener\_index (the index of the listener within https\_listeners which the cert applies toward). | `list(map(string))` | `[]` | no |
| <a name="input_http_tcp_listener_rules"></a> [http\_tcp\_listener\_rules](#input\_http\_tcp\_listener\_rules) | A list of maps describing the Listener Rules for this ALB. Required key/values: actions, conditions. Optional key/values: priority, http\_tcp\_listener\_index (default to http\_tcp\_listeners[count.index]) | `list(any)` | `[]` | no |
| <a name="input_http_tcp_listeners"></a> [http\_tcp\_listeners](#input\_http\_tcp\_listeners) | A map of object describing the HTTP listeners or TCP ports for this LB.<br>- If `type = forward`. Required key/values: port, protocol, target\_group\_key<br>- If `type = redirect`. Required key/values: port, protocol, redirect<br>- If `type = fixed_response`. Required key/values: port, protocol, fixed\_response<br>- If `load_balancer_type = gateway && type = forward`. Required key/values: protocol, target\_group\_key | <pre>map(object({<br>    port             = optional(string)<br>    protocol         = optional(string)<br>    action_type      = optional(string, "forward")<br>    target_group_key = optional(string)<br>    redirect = optional(object({<br>      status_code = string<br>      host        = optional(string)<br>      path        = optional(string)<br>      port        = optional(string)<br>      protocol    = optional(string)<br>      query       = optional(string)<br>    }))<br>    fixed_response = optional(object({<br>      content_type = string<br>      message_body = optional(string)<br>      status_code  = optional(string)<br>    }))<br>    tags = optional(map(string))<br>  }))</pre> | `{}` | no |
| <a name="input_https_listener_rules"></a> [https\_listener\_rules](#input\_https\_listener\_rules) | A list of maps describing the Listener Rules for this ALB. Required key/values: actions, conditions. Optional key/values: priority, https\_listener\_index (default to https\_listeners[count.index]) | `map(any)` | `{}` | no |
| <a name="input_https_listeners"></a> [https\_listeners](#input\_https\_listeners) | A map of object describing the HTTPS listeners or TLS ports for this LB.<br>- If `type = forward`. Required key/values: port, protocol, certificate\_arn, target\_group\_key<br>- If `type = redirect`. Required key/values: port, protocol, certificate\_arn, redirect<br>- If `type = fixed_response`. Required key/values: port, protocol, certificate\_arn, fixed\_response<br>- If `type = authenticate_cognito`. Required key/values: port, protocol, authenticate\_cognito, target\_group\_key<br>- If `type = authenticate_oidc`. Required key/values: port, protocol, authenticate\_oidc, target\_group\_key | <pre>map(object({<br>    port             = optional(string)<br>    protocol         = optional(string)<br>    action_type      = optional(string, "forward")<br>    certificate_arn  = optional(string)<br>    ssl_policy       = optional(string, "ELBSecurityPolicy-TLS13-1-2-2021-06")<br>    alpn_policy      = optional(string)<br>    target_group_key = optional(string)<br>    redirect = optional(object({<br>      status_code = string<br>      host        = optional(string)<br>      path        = optional(string)<br>      port        = optional(string)<br>      protocol    = optional(string)<br>      query       = optional(string)<br>    }))<br>    fixed_response = optional(object({<br>      content_type = string<br>      message_body = optional(string)<br>      status_code  = optional(string)<br>    }))<br>    authenticate_cognito = optional(any, null)<br>    authenticate_oidc    = optional(any, null)<br>    tags                 = optional(map(string))<br>  }))</pre> | `{}` | no |
| <a name="input_idle_timeout"></a> [idle\_timeout](#input\_idle\_timeout) | The time in seconds that the connection is allowed to be idle. | `number` | `60` | no |
| <a name="input_internal"></a> [internal](#input\_internal) | Boolean determining if the load balancer is internal or externally facing. | `bool` | `true` | no |
| <a name="input_ip_address_type"></a> [ip\_address\_type](#input\_ip\_address\_type) | The type of IP addresses used by the subnets for your load balancer. The possible values are ipv4 and dualstack. | `string` | `"ipv4"` | no |
| <a name="input_listener_ssl_policy_default"></a> [listener\_ssl\_policy\_default](#input\_listener\_ssl\_policy\_default) | The security policy if using HTTPS externally on the load balancer. [See](https://docs.aws.amazon.com/elasticloadbalancing/latest/classic/elb-security-policy-table.html). | `string` | `"ELBSecurityPolicy-FS-1-2-Res-2020-10"` | no |
| <a name="input_listener_tags"></a> [listener\_tags](#input\_listener\_tags) | Tags to add to the Listener. | `map(string)` | `{}` | no |
| <a name="input_load_balancer_tags"></a> [load\_balancer\_tags](#input\_load\_balancer\_tags) | Tags to add to the Load balancer. | `map(string)` | `{}` | no |
| <a name="input_load_balancer_type"></a> [load\_balancer\_type](#input\_load\_balancer\_type) | The type of load balancer to create. Possible values are application or network. | `string` | `"application"` | no |
| <a name="input_master_prefix"></a> [master\_prefix](#input\_master\_prefix) | To specify a key prefix for aws resource | `string` | `"dso"` | no |
| <a name="input_preserve_host_header"></a> [preserve\_host\_header](#input\_preserve\_host\_header) | Indicates whether Host header should be preserve and forward to targets without any change. Defaults to false. | `bool` | `false` | no |
| <a name="input_record_name"></a> [record\_name](#input\_record\_name) | Name of the A record to create | `string` | `null` | no |
| <a name="input_replication_configuration"></a> [replication\_configuration](#input\_replication\_configuration) | Map containing cross-region replication configuration. | `any` | `{}` | no |
| <a name="input_replication_destination_bucket"></a> [replication\_destination\_bucket](#input\_replication\_destination\_bucket) | Name of the destination bucket, required if you do not specify custom policy for replication IAM role | `string` | `""` | no |
| <a name="input_s3_acl"></a> [s3\_acl](#input\_s3\_acl) | ACL to apply to the S3 bucket | `string` | `"log-delivery-write"` | no |
| <a name="input_s3_bucket_name"></a> [s3\_bucket\_name](#input\_s3\_bucket\_name) | The name of the s3 bucket to export the patch log to | `string` | `"elb-logs"` | no |
| <a name="input_s3_kms_key_arn"></a> [s3\_kms\_key\_arn](#input\_s3\_kms\_key\_arn) | The ARN of the KMS CMK to use for encryption | `string` | `null` | no |
| <a name="input_s3_lifecycle_rule"></a> [s3\_lifecycle\_rule](#input\_s3\_lifecycle\_rule) | List of maps containing configuration of object lifecycle management. | `any` | <pre>[<br>  {<br>    "enabled": true,<br>    "expiration": {<br>      "days": 90,<br>      "expired_object_delete_marker": true<br>    },<br>    "filter": {<br>      "prefix": "*"<br>    },<br>    "id": "log-delivery",<br>    "transition": [<br>      {<br>        "days": 30,<br>        "storage_class": "ONEZONE_IA"<br>      },<br>      {<br>        "days": 60,<br>        "storage_class": "GLACIER"<br>      }<br>    ]<br>  }<br>]</pre> | no |
| <a name="input_s3_public_access_block"></a> [s3\_public\_access\_block](#input\_s3\_public\_access\_block) | Manages S3 account-level Public Access Block configuration. For more information about these settings, see the AWS S3 Block Public Access documentation. | <pre>object({<br>    block_public_acls       = optional(bool, true)<br>    block_public_policy     = optional(bool, true)<br>    restrict_public_buckets = optional(bool, true)<br>    ignore_public_acls      = optional(bool, true)<br>  })</pre> | `{}` | no |
| <a name="input_s3_server_access_logging"></a> [s3\_server\_access\_logging](#input\_s3\_server\_access\_logging) | Map containing access bucket logging configuration. | <pre>object({<br>    target_bucket = optional(string)<br>    target_prefix = optional(string)<br>  })</pre> | `null` | no |
| <a name="input_s3_sse_algorithm"></a> [s3\_sse\_algorithm](#input\_s3\_sse\_algorithm) | The server-side encryption algorithm to use | `string` | `"AES256"` | no |
| <a name="input_s3_tags"></a> [s3\_tags](#input\_s3\_tags) | Additional tags for S3 bucket | `map(string)` | `{}` | no |
| <a name="input_security_group_tags"></a> [security\_group\_tags](#input\_security\_group\_tags) | Tags to add to the Security Group. | `map(string)` | `{}` | no |
| <a name="input_security_groups"></a> [security\_groups](#input\_security\_groups) | The `security_groups` variable is a map of maps, where each map represents an AWS Security Group.<br>  The key of each entry acts as the Security Group name.<br>  List of available attributes of each Security Group entry:<br>  - `rules`: A list of objects representing a Security Group rule. The key of each entry acts as the name of the rule and<br>      needs to be unique across all rules in the Security Group.<br>      List of attributes available to define a Security Group rule:<br>      - `description`: Security Group description.<br>      - `type`: Specifies if rule will be evaluated on ingress (inbound) or egress (outbound) traffic.<br>      - `cidr_blocks`: List of CIDR blocks - for ingress, determines the traffic that can reach your instance. For egress<br>      Determines the traffic that can leave your instance, and where it can go.<br><br><br>  Example:<pre>security_groups = {<br>    elb = {<br>      name = "elb"<br>      rules = {<br>        all-outbound = {<br>          description = "Permit All traffic outbound"<br>          type        = "egress", from_port = "0", to_port = "0", protocol = "-1"<br>          cidr_blocks = ["0.0.0.0/0"]<br>        }<br>        https-inbound = {<br>          description = "Permit HTTPS"<br>          type        = "ingress", from_port = "443", to_port = "443", protocol = "tcp"<br>          cidr_blocks = ["10.0.0.0/8"]<br>        }<br>        http-inbound = {<br>          description = "Permit HTTP"<br>          type        = "ingress", from_port = "80", to_port = "80", protocol = "tcp"<br>          cidr_blocks = ["10.0.0.0/8"]<br>        }<br>      }<br>    }<br>  }</pre> | <pre>map(object({<br>    name = optional(string)<br>    rules = map(object({<br>      from_port   = string<br>      to_port     = string<br>      protocol    = string<br>      type        = string<br>      cidr_blocks = optional(list(string), null)<br>      description = optional(string)<br>      self        = optional(string)<br>    }))<br>  }))</pre> | <pre>{<br>  "elb": {<br>    "rules": {<br>      "all-outbound": {<br>        "cidr_blocks": [<br>          "0.0.0.0/0"<br>        ],<br>        "description": "Permit All traffic outbound",<br>        "from_port": "0",<br>        "protocol": "-1",<br>        "to_port": "0",<br>        "type": "egress"<br>      },<br>      "http-inbound": {<br>        "cidr_blocks": [<br>          "10.0.0.0/8"<br>        ],<br>        "description": "Permit HTTP",<br>        "from_port": "80",<br>        "protocol": "tcp",<br>        "to_port": "80",<br>        "type": "ingress"<br>      },<br>      "https-inbound": {<br>        "cidr_blocks": [<br>          "10.0.0.0/8"<br>        ],<br>        "description": "Permit HTTPS",<br>        "from_port": "443",<br>        "protocol": "tcp",<br>        "to_port": "443",<br>        "type": "ingress"<br>      }<br>    }<br>  }<br>}</pre> | no |
| <a name="input_subnet_by_tag"></a> [subnet\_by\_tag](#input\_subnet\_by\_tag) | Tag Name of subnet to get list of subnets. | `string` | `null` | no |
| <a name="input_subnet_mapping"></a> [subnet\_mapping](#input\_subnet\_mapping) | A list of subnet mapping blocks describing subnets to attach to network load balancer | <pre>list(object({<br>    subnet_id            = string<br>    allocation_id        = optional(string)<br>    private_ipv4_address = optional(string)<br>    ipv6_address         = optional(string)<br>  }))</pre> | `[]` | no |
| <a name="input_subnets"></a> [subnets](#input\_subnets) | A list of subnets to associate with the load balancer. e.g. ['subnet-1a2b3c4d','subnet-1a2b3c4e','subnet-1a2b3c4f'] | `list(string)` | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_target_groups"></a> [target\_groups](#input\_target\_groups) | A list of maps containing key/value pairs that define the target groups to be created. Order of these maps is important and the index of these are to be referenced in listener definitions. Required key/values: name, backend\_protocol, backend\_port | <pre>map(object({<br>    name                               = string<br>    backend_port                       = optional(string)<br>    backend_protocol                   = optional(string)<br>    protocol_version                   = optional(string)<br>    target_type                        = optional(string, "instance")<br>    deregistration_delay               = optional(number, 300)<br>    slow_start                         = optional(number, 0)<br>    proxy_protocol_v2                  = optional(bool, false)<br>    lambda_multi_value_headers_enabled = optional(bool, false)<br>    load_balancing_algorithm_type      = optional(string)<br>    preserve_client_ip                 = optional(string)<br>    ip_address_type                    = optional(string, "ipv4")<br>    health_check = optional(object({<br>      enabled             = optional(bool, true)<br>      interval            = optional(number, 10)<br>      path                = optional(string)<br>      port                = optional(string, "traffic-port")<br>      healthy_threshold   = optional(number, 3)<br>      unhealthy_threshold = optional(number, 3)<br>      timeout             = optional(string)<br>      protocol            = optional(string)<br>      matcher             = optional(string)<br>    }))<br>    stickiness = optional(object({<br>      enabled         = optional(bool, true)<br>      cookie_duration = optional(number, 86400)<br>      type            = string<br>      cookie_name     = optional(string)<br>    }))<br>    targets = optional(map(object({<br>      target_id         = string<br>      port              = optional(string)<br>      availability_zone = optional(string)<br>    })), {})<br>  }))</pre> | `{}` | no |
| <a name="input_timeouts"></a> [timeouts](#input\_timeouts) | Define maximum timeout for creating, updating, and deleting ALB resources | <pre>object({<br>    create = optional(string, "10m")<br>    update = optional(string, "10m")<br>    delete = optional(string, "10m")<br>  })</pre> | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The VPC ID where Security Group will be created. | `string` | `null` | no |
| <a name="input_vpc_security_group_ids"></a> [vpc\_security\_group\_ids](#input\_vpc\_security\_group\_ids) | The security groups to attach to the load balancer. e.g. ["sg-edcd9784","sg-edcd9785"] | `list(string)` | `[]` | no |
| <a name="input_xff_header_processing_mode"></a> [xff\_header\_processing\_mode](#input\_xff\_header\_processing\_mode) | Determines how the load balancer modifies the X-Forwarded-For header in the HTTP request before sending the request to the target. | `string` | `"append"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_http_tcp_listener_arns"></a> [http\_tcp\_listener\_arns](#output\_http\_tcp\_listener\_arns) | The ARN of the TCP and HTTP load balancer listeners created. |
| <a name="output_http_tcp_listener_ids"></a> [http\_tcp\_listener\_ids](#output\_http\_tcp\_listener\_ids) | The IDs of the TCP and HTTP load balancer listeners created. |
| <a name="output_https_listener_arns"></a> [https\_listener\_arns](#output\_https\_listener\_arns) | The ARNs of the HTTPS load balancer listeners created. |
| <a name="output_https_listener_ids"></a> [https\_listener\_ids](#output\_https\_listener\_ids) | The IDs of the load balancer listeners created. |
| <a name="output_lb_arn"></a> [lb\_arn](#output\_lb\_arn) | The ID and ARN of the load balancer we created. |
| <a name="output_lb_arn_suffix"></a> [lb\_arn\_suffix](#output\_lb\_arn\_suffix) | ARN suffix of our load balancer - can be used with CloudWatch. |
| <a name="output_lb_dns_name"></a> [lb\_dns\_name](#output\_lb\_dns\_name) | The DNS name of the load balancer. |
| <a name="output_lb_id"></a> [lb\_id](#output\_lb\_id) | The ID and ARN of the load balancer we created. |
| <a name="output_lb_ips"></a> [lb\_ips](#output\_lb\_ips) | The IPs load balancer we created. |
| <a name="output_lb_zone_id"></a> [lb\_zone\_id](#output\_lb\_zone\_id) | The zone\_id of the load balancer to assist with creating DNS records. |
| <a name="output_security_group_id"></a> [security\_group\_id](#output\_security\_group\_id) | ID of the security group |
| <a name="output_target_group_arn_suffixes"></a> [target\_group\_arn\_suffixes](#output\_target\_group\_arn\_suffixes) | ARN suffixes of our target groups - can be used with CloudWatch. |
| <a name="output_target_group_arns"></a> [target\_group\_arns](#output\_target\_group\_arns) | ARNs of the target groups. Useful for passing to your Auto Scaling group. |
| <a name="output_target_group_attachments"></a> [target\_group\_attachments](#output\_target\_group\_attachments) | ARNs of the target group attachment IDs. |
| <a name="output_target_group_names"></a> [target\_group\_names](#output\_target\_group\_names) | Name of the target group. Useful for passing to your CodeDeploy Deployment Group. |
