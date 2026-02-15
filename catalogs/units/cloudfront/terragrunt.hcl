include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  // NOTE: Take note that this source here uses
  // a Git URL instead of a local path.
  //
  // This is because units and stacks are generated
  // as shallow directories when consumed.
  //
  // Assume that a user consuming this unit will exclusively have access
  // to the directory this file is in, and nothing else in this repository.
  
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/cloudfront"

}

inputs = {
  name                = values.cloudfront_name
  create_s3_bucket    = values.create_s3_bucket
  s3_bucket_name      = values.s3_bucket_name
  enabled             = values.enabled
  aliases             = values.aliases
  default_root_object = values.default_root_object
  price_class         = values.price_class
  route53_zone_id     = values.route53_zone_id
  create_route53_records = values.create_route53_records
  custom_s3_policy    = values.custom_s3_policy
  # SSL Configuration
  cloudfront_default_certificate = values.cloudfront_default_certificate
  acm_certificate_arn           = values.acm_certificate_arn
  ssl_support_method            = values.ssl_support_method
  minimum_protocol_version      = values.minimum_protocol_version
  
  # Cache Configuration
  viewer_protocol_policy = values.viewer_protocol_policy
  cache_policy_id       = values.cache_policy_id
  origin_request_policy_id = values.origin_request_policy_id
  
  # Custom Origin (if not using S3)
  origin_domain_name    = values.origin_domain_name
  custom_origin_config  = values.custom_origin_config
  
  # Logging
  logging_config = values.logging_config
  
  # WAF
  web_acl_id = values.web_acl_id
  
  # TTL Settings
  default_ttl = values.default_ttl
  max_ttl     = values.max_ttl
  min_ttl     = values.min_ttl
  
  # Geo Restriction
  geo_restriction_type      = values.geo_restriction_type
  geo_restriction_locations = values.geo_restriction_locations
  
  # Custom Error Pages
  custom_error_responses = values.custom_error_responses
  
  # Ordered Cache Behaviors
  ordered_cache_behaviors = values.ordered_cache_behaviors
  
  # Function Associations
  function_associations        = values.function_associations
  lambda_function_associations = values.lambda_function_associations
  
  tags = values.tags
}