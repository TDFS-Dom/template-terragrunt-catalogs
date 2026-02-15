# CloudFront Module

This module creates a CloudFront distribution with an optional S3 bucket as the origin. It automatically configures S3 bucket policies for CloudFront access and supports custom policy additions.

## Features

- **Auto S3 Creation**: Automatically creates an S3 bucket with CloudFront-optimized settings
- **Default Security**: S3 bucket blocked from public access with Origin Access Control (OAC)
- **Default Policies**: Automatically creates S3 bucket policy for CloudFront access
- **Custom Policies**: Supports adding custom S3 bucket policy statements
- **Flexible Origin**: Can use existing origins instead of creating S3 bucket
- **Complete CloudFront Configuration**: Supports all CloudFront distribution options

## Usage

### Basic Usage with Auto-Created S3 Bucket

```hcl
module "cloudfront" {
  source = "../../modules/cloudfront"

  name = "my-website"
  
  # Optional: customize S3 bucket name
  s3_bucket_name = "my-custom-bucket-name"
  
  # CloudFront settings
  aliases = ["example.com", "www.example.com"]
  default_root_object = "index.html"
  
  tags = {
    Environment = "production"
    Project     = "my-website"
  }
}
```

### With Custom S3 Policies

```hcl
module "cloudfront" {
  source = "../../modules/cloudfront"

  name = "my-website"
  
  # Add custom S3 policy statements
  custom_s3_policy = [
    {
      Sid    = "AllowSpecificUserAccess"
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::123456789012:user/my-user"
      }
      Action   = ["s3:GetObject", "s3:PutObject"]
      Resource = "arn:aws:s3:::my-bucket/*"
    }
  ]
  
  tags = {
    Environment = "production"
  }
}
```

### Using Existing Origin (No S3 Creation)

```hcl
module "cloudfront" {
  source = "../../modules/cloudfront"

  name = "my-api-cdn"
  
  # Disable S3 bucket creation
  create_s3_bucket = false
  
  # Use existing origin
  origin_domain_name = "api.example.com"
  origin_id          = "APIOrigin"
  
  # Custom origin configuration
  custom_origin_config = {
    http_port              = 80
    https_port             = 443
    origin_protocol_policy = "https-only"
    origin_ssl_protocols   = ["TLSv1.2"]
  }
  
  tags = {
    Environment = "production"
  }
}
```

### Advanced Configuration

```hcl
module "cloudfront" {
  source = "../../modules/cloudfront"

  name = "advanced-website"
  
  # CloudFront settings
  aliases                 = ["example.com"]
  price_class            = "PriceClass_100"
  default_root_object    = "index.html"
  
  # SSL Certificate
  cloudfront_default_certificate = false
  acm_certificate_arn           = "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012"
  ssl_support_method            = "sni-only"
  minimum_protocol_version      = "TLSv1.2_2021"
  
  # Cache behaviors
  ordered_cache_behaviors = [
    {
      path_pattern           = "/api/*"
      target_origin_id       = "APIOrigin"
      viewer_protocol_policy = "https-only"
      allowed_methods        = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
      cached_methods         = ["GET", "HEAD"]
      compress               = true
      cache_policy_id        = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
      origin_request_policy_id = "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf"
      min_ttl                = 0
      default_ttl            = 0
      max_ttl                = 0
    }
  ]
  
  # Custom error responses
  custom_error_responses = [
    {
      error_code            = 404
      response_code         = 404
      response_page_path    = "/404.html"
      error_caching_min_ttl = 300
    }
  ]
  
  # Logging
  logging_config = {
    include_cookies = false
    bucket          = "my-cloudfront-logs.s3.amazonaws.com"
    prefix          = "cloudfront-logs/"
  }
  
  tags = {
    Environment = "production"
    Project     = "advanced-website"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name for the CloudFront distribution and related resources | `string` | n/a | yes |
| create_s3_bucket | Whether to create an S3 bucket for the CloudFront distribution | `bool` | `true` | no |
| s3_bucket_name | Name of the S3 bucket. If null, a random name will be generated | `string` | `null` | no |
| custom_s3_policy | Custom S3 bucket policy statements to add to the default policy | `list(any)` | `null` | no |
| enabled | Whether the distribution is enabled | `bool` | `true` | no |
| aliases | List of aliases for the distribution | `list(string)` | `[]` | no |
| default_root_object | Default root object for the distribution | `string` | `"index.html"` | no |
| price_class | Price class for the distribution | `string` | `"PriceClass_All"` | no |
| viewer_protocol_policy | Viewer protocol policy for the default cache behavior | `string` | `"redirect-to-https"` | no |
| tags | Tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| distribution_id | ID of the CloudFront distribution |
| distribution_arn | ARN of the CloudFront distribution |
| distribution_domain_name | Domain name of the CloudFront distribution |
| distribution_hosted_zone_id | Hosted zone ID of the CloudFront distribution |
| s3_bucket_id | ID of the S3 bucket (if created) |
| s3_bucket_arn | ARN of the S3 bucket (if created) |
| origin_access_control_id | ID of the Origin Access Control (if created) |

## Default S3 Bucket Policy

When `create_s3_bucket = true`, the module automatically creates an S3 bucket policy that allows CloudFront to access the bucket objects. The default policy includes:

- `s3:GetObject` permission for CloudFront service principal
- Condition to restrict access to the specific CloudFront distribution
- Origin Access Control (OAC) for secure access

## Custom S3 Policies

You can add custom policy statements using the `custom_s3_policy` variable. These will be merged with the default CloudFront access policy.

## Security Features

- S3 bucket public access is blocked by default
- Uses Origin Access Control (OAC) instead of legacy Origin Access Identity (OAI)
- Server-side encryption enabled on S3 bucket
- HTTPS redirect by default

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 5.0 |
| random | >= 3.0 |