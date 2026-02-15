locals {
  create_s3_bucket = var.create_s3_bucket
  s3_bucket_name   = var.s3_bucket_name != null ? var.s3_bucket_name : "${var.name}-${random_id.bucket_suffix.hex}"
  
  default_s3_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipalReadOnly"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.s3_bucket[0].arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.distribution.arn
          }
        }
      }
    ]
  })
  
  combined_policy = var.custom_s3_policy != null && length(try(tolist(var.custom_s3_policy), [])) > 0 ? jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      jsondecode(local.default_s3_policy).Statement,
      tolist(var.custom_s3_policy)
    )
  }) : local.default_s3_policy

  # Route53 configuration
  create_route53_records = var.create_route53_records && length(var.aliases) > 0 && var.route53_zone_id != null
}