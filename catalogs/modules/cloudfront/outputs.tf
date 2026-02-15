output "distribution_id" {
  description = "ID of the CloudFront distribution"
  value       = aws_cloudfront_distribution.distribution.id
}

output "distribution_arn" {
  description = "ARN of the CloudFront distribution"
  value       = aws_cloudfront_distribution.distribution.arn
}

output "distribution_domain_name" {
  description = "Domain name of the CloudFront distribution"
  value       = aws_cloudfront_distribution.distribution.domain_name
}

output "distribution_hosted_zone_id" {
  description = "Hosted zone ID of the CloudFront distribution"
  value       = aws_cloudfront_distribution.distribution.hosted_zone_id
}

output "distribution_status" {
  description = "Current status of the CloudFront distribution"
  value       = aws_cloudfront_distribution.distribution.status
}

output "distribution_etag" {
  description = "Current version of the CloudFront distribution"
  value       = aws_cloudfront_distribution.distribution.etag
}

output "s3_bucket_id" {
  description = "ID of the S3 bucket (if created)"
  value       = local.create_s3_bucket ? aws_s3_bucket.s3_bucket[0].id : null
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket (if created)"
  value       = local.create_s3_bucket ? aws_s3_bucket.s3_bucket[0].arn : null
}

output "s3_bucket_domain_name" {
  description = "Domain name of the S3 bucket (if created)"
  value       = local.create_s3_bucket ? aws_s3_bucket.s3_bucket[0].bucket_domain_name : null
}

output "s3_bucket_regional_domain_name" {
  description = "Regional domain name of the S3 bucket (if created)"
  value       = local.create_s3_bucket ? aws_s3_bucket.s3_bucket[0].bucket_regional_domain_name : null
}

output "origin_access_control_id" {
  description = "ID of the Origin Access Control (if created)"
  value       = local.create_s3_bucket ? aws_cloudfront_origin_access_control.oac[0].id : null
}

output "route53_records_a" {
  description = "Map of Route53 A records created for aliases"
  value       = local.create_route53_records ? { for k, v in aws_route53_record.alias_records_a : k => v.fqdn } : {}
}

output "route53_records_aaaa" {
  description = "Map of Route53 AAAA records created for aliases"
  value       = local.create_route53_records ? { for k, v in aws_route53_record.alias_records_aaaa : k => v.fqdn } : {}
}

output "route53_zone_id" {
  description = "Route53 hosted zone ID used for records"
  value       = local.create_route53_records ? var.route53_zone_id : null
}