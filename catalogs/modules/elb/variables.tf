################################################################################
# Load Balancer Variables
################################################################################
variable "create_elb" {
  description = "Controls if the Load Balancer should be created"
  type        = bool
  default     = true
  validation {
    condition     = contains([true, false], var.create_elb)
    error_message = "Valid values for variable: create_elb are `true`, `false`."
  }
}

variable "drop_invalid_header_fields" {
  description = "Indicates whether invalid header fields are dropped in application load balancers. Defaults to false."
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.drop_invalid_header_fields)
    error_message = "Valid values for variable: drop_invalid_header_fields are `true`, `false`."
  }
}

variable "enable_deletion_protection" {
  description = "If true, deletion of the load balancer will be disabled via the AWS API. This will prevent Terraform from deleting the load balancer. Defaults to false."
  type        = bool
  default     = true
  validation {
    condition     = contains([true, false], var.enable_deletion_protection)
    error_message = "Valid values for variable: enable_deletion_protection are `true`, `false`."
  }
}

variable "enable_http2" {
  description = "Indicates whether HTTP/2 is enabled in application load balancers."
  type        = bool
  default     = true
  validation {
    condition     = contains([true, false], var.enable_http2)
    error_message = "Valid values for variable: enable_http2 are `true`, `false`."
  }
}

variable "enable_cross_zone_load_balancing" {
  description = "Indicates whether cross zone load balancing should be enabled in application load balancers."
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.enable_cross_zone_load_balancing)
    error_message = "Valid values for variable: enable_cross_zone_load_balancing are `true`, `false`."
  }
}

variable "preserve_host_header" {
  description = "Indicates whether Host header should be preserve and forward to targets without any change. Defaults to false."
  type        = bool
  default     = false
}

variable "xff_header_processing_mode" {
  description = "Determines how the load balancer modifies the X-Forwarded-For header in the HTTP request before sending the request to the target."
  type        = string
  default     = "append"
}

variable "enable_tls_version_and_cipher_suite_headers" {
  description = "Indicates whether the two headers (x-amzn-tls-version and x-amzn-tls-cipher-suite), which contain information about the negotiated TLS version and cipher suite, are added to the client request before sending it to the target."
  type        = bool
  default     = false
}

variable "enable_xff_client_port" {
  description = "Indicates whether the X-Forwarded-For header should preserve the source port that the client used to connect to the load balancer in application load balancers."
  type        = bool
  default     = true
}

variable "extra_ssl_certs" {
  description = "A list of maps describing any extra SSL certificates to apply to the HTTPS listeners. Required key/values: certificate_arn, https_listener_index (the index of the listener within https_listeners which the cert applies toward)."
  type        = list(map(string))
  default     = []
}

variable "https_listeners" {
  description = <<-EOF
  A map of object describing the HTTPS listeners or TLS ports for this LB.
  - If `type = forward`. Required key/values: port, protocol, certificate_arn, target_group_key
  - If `type = redirect`. Required key/values: port, protocol, certificate_arn, redirect
  - If `type = fixed_response`. Required key/values: port, protocol, certificate_arn, fixed_response
  - If `type = authenticate_cognito`. Required key/values: port, protocol, authenticate_cognito, target_group_key
  - If `type = authenticate_oidc`. Required key/values: port, protocol, authenticate_oidc, target_group_key
  EOF
  type = map(object({
    port             = optional(string)
    protocol         = optional(string)
    action_type      = optional(string, "forward")
    certificate_arn  = optional(string)
    ssl_policy       = optional(string, "ELBSecurityPolicy-TLS13-1-2-2021-06")
    alpn_policy      = optional(string)
    target_group_key = optional(string)
    redirect = optional(object({
      status_code = string
      host        = optional(string)
      path        = optional(string)
      port        = optional(string)
      protocol    = optional(string)
      query       = optional(string)
    }))
    fixed_response = optional(object({
      content_type = string
      message_body = optional(string)
      status_code  = optional(string)
    }))
    authenticate_cognito = optional(any, null)
    authenticate_oidc    = optional(any, null)
    tags                 = optional(map(string))
  }))
  default = {}
}

variable "http_tcp_listeners" {
  description = <<-EOF
  A map of object describing the HTTP listeners or TCP ports for this LB.
  - If `type = forward`. Required key/values: port, protocol, target_group_key
  - If `type = redirect`. Required key/values: port, protocol, redirect
  - If `type = fixed_response`. Required key/values: port, protocol, fixed_response
  - If `load_balancer_type = gateway && type = forward`. Required key/values: protocol, target_group_key
  EOF
  type = map(object({
    port             = optional(string)
    protocol         = optional(string)
    action_type      = optional(string, "forward")
    target_group_key = optional(string)
    redirect = optional(object({
      status_code = string
      host        = optional(string)
      path        = optional(string)
      port        = optional(string)
      protocol    = optional(string)
      query       = optional(string)
    }))
    fixed_response = optional(object({
      content_type = string
      message_body = optional(string)
      status_code  = optional(string)
    }))
    tags = optional(map(string))
  }))
  default = {}
}

variable "https_listener_rules" {
  description = "A list of maps describing the Listener Rules for this ALB. Required key/values: actions, conditions. Optional key/values: priority, https_listener_index (default to https_listeners[count.index])"
  type        = map(any)
  default     = {}
}

variable "http_tcp_listener_rules" {
  description = "A list of maps describing the Listener Rules for this ALB. Required key/values: actions, conditions. Optional key/values: priority, http_tcp_listener_index (default to http_tcp_listeners[count.index])"
  type        = list(any)
  default     = []
}

variable "listener_tags" {
  description = "Tags to add to the Listener."
  type        = map(string)
  default     = {}
}

variable "idle_timeout" {
  description = "The time in seconds that the connection is allowed to be idle."
  type        = number
  default     = 60
  validation {
    condition     = var.idle_timeout >= 0
    error_message = "Valid values for variable: idle_timeout must be greater than 0."
  }
}

variable "ip_address_type" {
  description = "The type of IP addresses used by the subnets for your load balancer. The possible values are ipv4 and dualstack."
  type        = string
  default     = "ipv4"
  validation {
    condition     = contains(["ipv4", "dualstack"], var.ip_address_type)
    error_message = "Valid values for variable: ip_address_type are `ipv4`, `dualstack`."
  }
}

variable "listener_ssl_policy_default" {
  description = "The security policy if using HTTPS externally on the load balancer. [See](https://docs.aws.amazon.com/elasticloadbalancing/latest/classic/elb-security-policy-table.html)."
  type        = string
  default     = "ELBSecurityPolicy-FS-1-2-Res-2020-10"
  validation {
    condition     = length(var.listener_ssl_policy_default) > 0
    error_message = "Valid values for variable: listener_ssl_policy_default cannot be empty."
  }
}

variable "internal" {
  description = "Boolean determining if the load balancer is internal or externally facing."
  type        = bool
  default     = true
  validation {
    condition     = contains([true, false], var.internal)
    error_message = "Valid values for variable: internal are `true`, `false`."
  }
}

variable "timeouts" {
  description = "Define maximum timeout for creating, updating, and deleting ALB resources"
  type = object({
    create = optional(string, "10m")
    update = optional(string, "10m")
    delete = optional(string, "10m")
  })
  default = {}
}

variable "elb_name" {
  description = "The resource name and Name tag of the load balancer."
  type        = string
  default     = null
  validation {
    condition     = length(var.elb_name) > 0
    error_message = "Valid values for variable: elb_name cannot be empty."
  }
}

variable "load_balancer_type" {
  description = "The type of load balancer to create. Possible values are application or network."
  type        = string
  default     = "application"
  validation {
    condition     = contains(["application", "network", "gateway"], var.load_balancer_type)
    error_message = "Valid values for variable: load_balancer_type are `application`, `network`, `gateway`."
  }
}

variable "load_balancer_tags" {
  description = "Tags to add to the Load balancer."
  type        = map(string)
  default     = {}
}

variable "access_logs" {
  description = "Map containing access logging configuration for load balancer."
  type = object({
    enabled = optional(bool, true)
    bucket  = string
    prefix  = optional(string)
  })
  default = null
}

variable "subnets" {
  description = "A list of subnets to associate with the load balancer. e.g. ['subnet-1a2b3c4d','subnet-1a2b3c4e','subnet-1a2b3c4f']"
  type        = list(string)
  default     = []
  validation {
    condition = (length(var.subnets) > 0 ? alltrue([
      for subnet in var.subnets : can(regex("^subnet-", subnet))
    ]) : length(var.subnets) == 0)
    error_message = "Valid values for variable: all value must be a valid Subnet Id. (ex: subnet-1a2b3c4f)"
  }
}

variable "subnet_mapping" {
  description = "A list of subnet mapping blocks describing subnets to attach to network load balancer"
  type = list(object({
    subnet_id            = string
    allocation_id        = optional(string)
    private_ipv4_address = optional(string)
    ipv6_address         = optional(string)
  }))
  default = []
}

variable "target_groups" {
  description = "A list of maps containing key/value pairs that define the target groups to be created. Order of these maps is important and the index of these are to be referenced in listener definitions. Required key/values: name, backend_protocol, backend_port"
  type = map(object({
    name                               = string
    backend_port                       = optional(string)
    backend_protocol                   = optional(string)
    protocol_version                   = optional(string)
    target_type                        = optional(string, "instance")
    deregistration_delay               = optional(number, 300)
    slow_start                         = optional(number, 0)
    proxy_protocol_v2                  = optional(bool, false)
    lambda_multi_value_headers_enabled = optional(bool, false)
    load_balancing_algorithm_type      = optional(string)
    preserve_client_ip                 = optional(string)
    ip_address_type                    = optional(string, "ipv4")
    health_check = optional(object({
      enabled             = optional(bool, true)
      interval            = optional(number, 10)
      path                = optional(string)
      port                = optional(string, "traffic-port")
      healthy_threshold   = optional(number, 3)
      unhealthy_threshold = optional(number, 3)
      timeout             = optional(string)
      protocol            = optional(string)
      matcher             = optional(string)
    }))
    stickiness = optional(object({
      enabled         = optional(bool, true)
      cookie_duration = optional(number, 86400)
      type            = string
      cookie_name     = optional(string)
    }))
    targets = optional(map(object({
      target_id         = string
      port              = optional(string)
      availability_zone = optional(string)
    })), {})
  }))
  default = {}
}

variable "enable_waf_fail_open" {
  description = "Indicates whether to route requests to targets if lb fails to forward the request to AWS WAF"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.enable_waf_fail_open)
    error_message = "Valid values for variable: enable_waf_fail_open are `true`, `false`."
  }
}

variable "desync_mitigation_mode" {
  description = "Determines how the load balancer handles requests that might pose a security risk to an application due to HTTP desync."
  type        = string
  default     = "defensive"
  validation {
    condition     = contains(["defensive", "monitor", "strictest"], var.desync_mitigation_mode)
    error_message = "Valid values for variable: desync_mitigation_mode are `defensive`, `monitor`, `strictest`."
  }
}

variable "vpc_security_group_ids" {
  description = "The security groups to attach to the load balancer. e.g. [\"sg-edcd9784\",\"sg-edcd9785\"]"
  type        = list(string)
  default     = []
  validation {
    condition = (length(var.vpc_security_group_ids) > 0 ? alltrue([
      for security_group in var.vpc_security_group_ids : can(regex("^sg-", security_group))
    ]) : length(var.vpc_security_group_ids) == 0)
    error_message = "Valid values for variable: all value must be valid Security Group Id. (ex: sg-edcd9784)"
  }
}

variable "subnet_by_tag" {
  description = "Tag Name of subnet to get list of subnets."
  type        = string
  default     = null
}

variable "vpc_id" {
  type        = string
  description = "The VPC ID where Security Group will be created."
  default     = null
  validation {
    condition     = can(regex("^vpc-", var.vpc_id))
    error_message = "Valid values for variable: must be a valid VPC Id. (ex: vpc-2f09a348)"
  }
}

################################################################################
# Security Variables
################################################################################

variable "create_security_group" {
  type        = bool
  default     = true
  description = "A boolean flag to determine whether to create Security Group."
  validation {
    condition     = contains([true, false], var.create_security_group)
    error_message = "Valid values for variable: create_security_group are `true`, `false`."
  }
}

variable "security_groups" {
  description = <<EOF
  The `security_groups` variable is a map of maps, where each map represents an AWS Security Group.
  The key of each entry acts as the Security Group name.
  List of available attributes of each Security Group entry:
  - `rules`: A list of objects representing a Security Group rule. The key of each entry acts as the name of the rule and
      needs to be unique across all rules in the Security Group.
      List of attributes available to define a Security Group rule:
      - `description`: Security Group description.
      - `type`: Specifies if rule will be evaluated on ingress (inbound) or egress (outbound) traffic.
      - `cidr_blocks`: List of CIDR blocks - for ingress, determines the traffic that can reach your instance. For egress
      Determines the traffic that can leave your instance, and where it can go.


  Example:
  ```
  security_groups = {
    elb = {
      name = "elb"
      rules = {
        all-outbound = {
          description = "Permit All traffic outbound"
          type        = "egress", from_port = "0", to_port = "0", protocol = "-1"
          cidr_blocks = ["0.0.0.0/0"]
        }
        https-inbound = {
          description = "Permit HTTPS"
          type        = "ingress", from_port = "443", to_port = "443", protocol = "tcp"
          cidr_blocks = ["10.0.0.0/8"]
        }
        http-inbound = {
          description = "Permit HTTP"
          type        = "ingress", from_port = "80", to_port = "80", protocol = "tcp"
          cidr_blocks = ["10.0.0.0/8"]
        }
      }
    }
  }
  ```
  EOF

  default = {
    elb = {
      rules = {
        all-outbound = {
          description = "Permit All traffic outbound"
          type        = "egress", from_port = "0", to_port = "0", protocol = "-1"
          cidr_blocks = ["0.0.0.0/0"]
        }
        https-inbound = {
          description = "Permit HTTPS"
          type        = "ingress", from_port = "443", to_port = "443", protocol = "tcp"
          cidr_blocks = ["10.0.0.0/8"]
        }
        http-inbound = {
          description = "Permit HTTP"
          type        = "ingress", from_port = "80", to_port = "80", protocol = "tcp"
          cidr_blocks = ["10.0.0.0/8"]
        }
      }
    }
  }

  type = map(object({
    name = optional(string)
    rules = map(object({
      from_port   = string
      to_port     = string
      protocol    = string
      type        = string
      cidr_blocks = optional(list(string), null)
      description = optional(string)
      self        = optional(string)
    }))
  }))
}

variable "security_group_tags" {
  description = "Tags to add to the Security Group."
  type        = map(string)
  default     = {}
}

################################################################################
# S3 Variables
################################################################################

variable "create_s3" {
  type        = bool
  default     = false
  description = "A boolean flag to determine whether to create S3 bucket"
  validation {
    condition     = contains([true, false], var.create_s3)
    error_message = "Valid values for variable: create_s3 are `true`, `false`."
  }
}

variable "s3_bucket_name" {
  type        = string
  description = "The name of the s3 bucket to export the patch log to"
  default     = "elb-logs"
}

variable "s3_sse_algorithm" {
  type        = string
  description = "The server-side encryption algorithm to use"
  default     = "AES256"
  validation {
    condition     = contains(["AES256", "aws:kms"], var.s3_sse_algorithm)
    error_message = "Valid values for variable: s3_sse_algorithm are `AES256 `, `aws:kms`."
  }
}

variable "s3_server_access_logging" {
  type = object({
    target_bucket = optional(string)
    target_prefix = optional(string)
  })
  default     = null
  description = "Map containing access bucket logging configuration."
}


variable "s3_acl" {
  type        = string
  default     = "log-delivery-write"
  description = "ACL to apply to the S3 bucket"
  validation {
    condition     = contains(["private", "public-read", "public-read-write", "aws-exec-read", "authenticated-read", "log-delivery-write"], var.s3_acl)
    error_message = "Valid values for variable: s3_acl are `private`, `public-read`, `public-read-write`, `aws-exec-read`, `authenticated-read`, `log-delivery-write`."
  }
}

variable "s3_public_access_block" {
  default     = {}
  description = "Manages S3 account-level Public Access Block configuration. For more information about these settings, see the AWS S3 Block Public Access documentation."
  type = object({
    block_public_acls       = optional(bool, true)
    block_public_policy     = optional(bool, true)
    restrict_public_buckets = optional(bool, true)
    ignore_public_acls      = optional(bool, true)
  })
}

variable "s3_kms_key_arn" {
  description = "The ARN of the KMS CMK to use for encryption"
  default     = null
  type        = string
  validation {
    condition     = var.s3_kms_key_arn != null ? can(regex("^arn:aws:kms:([a-zA-Z0-9\\-])+:[[:digit:]]{12}:key/.+", var.s3_kms_key_arn)) : true
    error_message = "Valid values for variable: must be a valid AWS KMS ARN. (ex: arn:aws:kms:us-east-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab)"
  }
}

variable "s3_lifecycle_rule" {
  description = "List of maps containing configuration of object lifecycle management."
  type        = any
  default = [
    {
      id      = "log-delivery"
      enabled = true
      filter = {
        prefix = "*"
      }
      transition = [
        {
          days          = 30
          storage_class = "ONEZONE_IA"
          }, {
          days          = 60
          storage_class = "GLACIER"
        }
      ]
      expiration = {
        days                         = 90
        expired_object_delete_marker = true
      }
    }
  ]
}

# Replication variable
variable "enable_replication" {
  type        = bool
  default     = false
  description = "A boolean flag to determine whether to enable S3 bucket replication"
  validation {
    condition     = contains([true, false], var.enable_replication)
    error_message = "Valid values for variable: create_s3 are `true`, `false`."
  }
}

variable "create_replication_role" {
  type        = bool
  description = "Flag to decide if create replication role or not"
  default     = true
}

variable "replication_destination_bucket" {
  description = "Name of the destination bucket, required if you do not specify custom policy for replication IAM role"
  type        = string
  default     = ""
}

variable "replication_configuration" {
  description = "Map containing cross-region replication configuration."
  type        = any
  default     = {}
}

variable "s3_tags" {
  description = "Additional tags for S3 bucket"
  type        = map(string)
  default     = {}
}

################################################################################
# Route 53 Variables
################################################################################

variable "create_dns" {
  default     = false
  type        = bool
  description = "A boolean flag to add record to route53"
  validation {
    condition     = contains([true, false], var.create_dns)
    error_message = "Valid values for variable: create_dns are `true`, `false`."
  }
}

variable "record_name" {
  type        = string
  description = "Name of the A record to create"
  default     = null
  validation {
    condition     = var.record_name != null ? can(regex("^[a-zA-Z0-9-\\-\\*]+$", var.record_name)) : true
    error_message = "Valid values for variable: record_name cannot be empty."
  }
}

variable "dns_zone_id" {
  type        = string
  description = "Route53 DNS Zone ID."
  default     = null
  validation {
    condition     = var.dns_zone_id != null ? can(regex("([a-zA-Z0-9\\-])+", var.dns_zone_id)) : true
    error_message = "Valid values for variable: dns_zone_id cannot be empty."
  }
}

variable "dns_zone_ttl" {
  type        = number
  default     = 60
  description = "The TTL of the record."
  validation {
    condition     = var.dns_zone_ttl > 0
    error_message = "Valid values for variable: dns_zone_ttl must be greater than 0."
  }
}

################################################################################
# Common Variables
################################################################################

variable "tags" {
  description = "A map of tags to add to all resources."
  type        = map(string)
  default     = {}
}

variable "additional_tags" {
  description = "Tags to add to the load balancer resource."
  type        = map(string)
  default     = {}
}

variable "master_prefix" {
  description = "To specify a key prefix for aws resource"
  type        = string
  default     = "dso"
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.master_prefix))
    error_message = "Valid values for variable: master_prefix cannot be empty."
  }
}

variable "aws_region" {
  description = "AWS Region name to deploy resources."
  type        = string
  default     = "ap-southeast-1"
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.aws_region))
    error_message = "Valid values for variable: must be valid AWS Region names. (ex: ap-southeast-1)"
  }
}

variable "assume_role" {
  description = "AssumeRole to manage the resources within account that owns"
  type        = string
  default     = null
  validation {
    condition     = var.assume_role != null ? can(regex("^arn:aws:iam::[[:digit:]]{12}:role/.+", var.assume_role)) : true
    error_message = "Valid values for variable: must be a valid AWS IAM role ARN. (ex: arn:aws:iam::111122223333:role/AWSAFTExecution)"
  }
}
