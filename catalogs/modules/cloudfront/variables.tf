variable "name" {
  description = "Name for the CloudFront distribution and related resources"
  type        = string
}

variable "create_s3_bucket" {
  description = "Whether to create an S3 bucket for the CloudFront distribution"
  type        = bool
  default     = true
}

variable "s3_bucket_name" {
  description = "Name of the S3 bucket. If null, a random name will be generated"
  type        = string
  default     = null
}

variable "custom_s3_policy" {
  description = "Custom S3 bucket policy statements to add to the default policy"
  type        = any
  default     = null
  validation {
    condition = var.custom_s3_policy == null || can(tolist(var.custom_s3_policy))
    error_message = "custom_s3_policy must be a list or null."
  }
}

variable "enabled" {
  description = "Whether the distribution is enabled"
  type        = bool
  default     = true
}

variable "is_ipv6_enabled" {
  description = "Whether IPv6 is enabled for the distribution"
  type        = bool
  default     = true
}

variable "comment" {
  description = "Comment for the distribution"
  type        = string
  default     = ""
}

variable "default_root_object" {
  description = "Default root object for the distribution"
  type        = string
  default     = "index.html"
}

variable "price_class" {
  description = "Price class for the distribution"
  type        = string
  default     = "PriceClass_All"
  validation {
    condition     = contains(["PriceClass_All", "PriceClass_200", "PriceClass_100"], var.price_class)
    error_message = "Price class must be one of: PriceClass_All, PriceClass_200, PriceClass_100."
  }
}

variable "aliases" {
  description = "List of aliases for the distribution"
  type        = list(string)
  default     = []
}

variable "web_acl_id" {
  description = "WAF Web ACL ID to associate with the distribution"
  type        = string
  default     = null
}

variable "origin_domain_name" {
  description = "Domain name of the origin (used when not creating S3 bucket)"
  type        = string
  default     = null
}

variable "origin_id" {
  description = "Origin ID for the distribution"
  type        = string
  default     = "S3Origin"
}

variable "custom_origin_config" {
  description = "Custom origin configuration"
  type = object({
    http_port              = number
    https_port             = number
    origin_protocol_policy = string
    origin_ssl_protocols   = list(string)
  })
  default = null
}

variable "viewer_protocol_policy" {
  description = "Viewer protocol policy for the default cache behavior"
  type        = string
  default     = "redirect-to-https"
  validation {
    condition     = contains(["allow-all", "redirect-to-https", "https-only"], var.viewer_protocol_policy)
    error_message = "Viewer protocol policy must be one of: allow-all, redirect-to-https, https-only."
  }
}

variable "allowed_methods" {
  description = "List of allowed HTTP methods"
  type        = list(string)
  default     = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
}

variable "cached_methods" {
  description = "List of cached HTTP methods"
  type        = list(string)
  default     = ["GET", "HEAD"]
}

variable "compress" {
  description = "Whether to compress content for web requests"
  type        = bool
  default     = true
}

variable "cache_policy_id" {
  description = "Cache policy ID for the distribution"
  type        = string
  default     = null
}

variable "origin_request_policy_id" {
  description = "Origin request policy ID for the distribution"
  type        = string
  default     = null
}

variable "forwarded_values" {
  description = "Forwarded values configuration (legacy)"
  type = object({
    query_string = bool
    headers      = list(string)
    cookies = object({
      forward           = string
      whitelisted_names = list(string)
    })
  })
  default = null
}

variable "function_associations" {
  description = "CloudFront function associations"
  type = list(object({
    event_type   = string
    function_arn = string
  }))
  default = []
}

variable "lambda_function_associations" {
  description = "Lambda@Edge function associations"
  type = list(object({
    event_type   = string
    lambda_arn   = string
    include_body = bool
  }))
  default = []
}

variable "min_ttl" {
  description = "Minimum TTL for the default cache behavior"
  type        = number
  default     = 0
}

variable "default_ttl" {
  description = "Default TTL for the default cache behavior"
  type        = number
  default     = 86400
}

variable "max_ttl" {
  description = "Maximum TTL for the default cache behavior"
  type        = number
  default     = 31536000
}

variable "ordered_cache_behaviors" {
  description = "List of ordered cache behaviors"
  type = list(object({
    path_pattern             = string
    target_origin_id         = string
    viewer_protocol_policy   = string
    allowed_methods          = list(string)
    cached_methods           = list(string)
    compress                 = bool
    cache_policy_id          = string
    origin_request_policy_id = string
    forwarded_values = object({
      query_string = bool
      headers      = list(string)
      cookies = object({
        forward           = string
        whitelisted_names = list(string)
      })
    })
    function_associations = list(object({
      event_type   = string
      function_arn = string
    }))
    lambda_function_associations = list(object({
      event_type   = string
      lambda_arn   = string
      include_body = bool
    }))
    min_ttl     = number
    default_ttl = number
    max_ttl     = number
  }))
  default = []
}

variable "geo_restriction_type" {
  description = "Type of geo restriction"
  type        = string
  default     = "none"
  validation {
    condition     = contains(["none", "whitelist", "blacklist"], var.geo_restriction_type)
    error_message = "Geo restriction type must be one of: none, whitelist, blacklist."
  }
}

variable "geo_restriction_locations" {
  description = "List of country codes for geo restriction"
  type        = list(string)
  default     = []
}

variable "cloudfront_default_certificate" {
  description = "Whether to use the default CloudFront certificate"
  type        = bool
  default     = true
}

variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate to use"
  type        = string
  default     = null
}

variable "ssl_support_method" {
  description = "SSL support method"
  type        = string
  default     = null
}

variable "minimum_protocol_version" {
  description = "Minimum protocol version"
  type        = string
  default     = "TLSv1.2_2021"
}

variable "custom_error_responses" {
  description = "List of custom error responses"
  type = list(object({
    error_code            = number
    response_code         = number
    response_page_path    = string
    error_caching_min_ttl = number
  }))
  default = []
}

variable "logging_config" {
  description = "Logging configuration"
  type = object({
    include_cookies = bool
    bucket          = string
    prefix          = string
  })
  default = null
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "create_route53_records" {
  description = "Whether to create Route53 records for aliases"
  type        = bool
  default     = false
}

variable "route53_zone_id" {
  description = "Route53 hosted zone ID to create records in"
  type        = string
  default     = null
}