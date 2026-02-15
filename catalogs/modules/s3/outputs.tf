output "s3_bucket_name" {
  description = "The S3 bucket name (legacy - use s3_buckets for multiple buckets)."
  value       = length(aws_s3_bucket.s3_bucket) > 0 ? values(aws_s3_bucket.s3_bucket)[0].id : ""
}

output "s3_bucket_arn" {
  description = "The S3 bucket ARN (legacy - use s3_buckets for multiple buckets)."
  value       = length(aws_s3_bucket.s3_bucket) > 0 ? values(aws_s3_bucket.s3_bucket)[0].arn : ""
}

output "s3_buckets" {
  description = "Map of S3 bucket information."
  value = {
    for key, bucket in aws_s3_bucket.s3_bucket : key => {
      id                = bucket.id
      arn               = bucket.arn
      bucket_name       = bucket.bucket
      hosted_zone_id    = bucket.hosted_zone_id
      region            = bucket.region
      website_endpoint  = bucket.website_endpoint
      website_domain    = bucket.website_domain
    }
  }
}

output "s3_bucket_names" {
  description = "Map of S3 bucket names by key."
  value = {
    for key, bucket in aws_s3_bucket.s3_bucket : key => bucket.id
  }
}

output "s3_bucket_arns" {
  description = "Map of S3 bucket ARNs by key."
  value = {
    for key, bucket in aws_s3_bucket.s3_bucket : key => bucket.arn
  }
}

output "s3_bucket_notification_id" {
  description = "The S3 bucket notification id"
  value       = try(aws_s3_bucket_notification.notification[0].id, "")
}

output "replication_role_name" {
  description = "S3 replication_role_name"
  value       = try(aws_iam_role.replication_role[0].name, "")
}
