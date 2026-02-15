# SNS Terraform Module

This module creates an Amazon Simple Notification Service (SNS) topic with optional subscriptions and comprehensive configuration options.

## Features

- Standard and FIFO SNS topics
- Multiple subscription types (SQS, Lambda, HTTP, Email, etc.)
- Delivery feedback configurations
- KMS encryption support
- Content-based deduplication for FIFO topics
- Flexible subscription management

## Usage

### Basic SNS Topic

```hcl
module "sns_topic" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sns"

  name         = "my-notification-topic"
  display_name = "My Notification Topic"
  
  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

### SNS Topic with Subscriptions

```hcl
module "sns_with_subscriptions" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sns"

  name         = "order-notifications"
  display_name = "Order Notifications"
  
  subscriptions = [
    {
      protocol = "sqs"
      endpoint = "arn:aws:sqs:us-east-1:123456789012:order-queue"
      raw_message_delivery = true
    },
    {
      protocol = "email"
      endpoint = "admin@example.com"
      endpoint_auto_confirms = false
    },
    {
      protocol = "lambda"
      endpoint = "arn:aws:lambda:us-east-1:123456789012:function:process-order"
    }
  ]

  tags = {
    Environment = "production"
    Service     = "orders"
  }
}
```

### FIFO SNS Topic

```hcl
module "fifo_sns_topic" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sns"

  name                        = "order-updates.fifo"
  display_name                = "Order Updates FIFO"
  fifo_topic                  = true
  content_based_deduplication = true
  
  subscriptions = [
    {
      protocol = "sqs"
      endpoint = "arn:aws:sqs:us-east-1:123456789012:order-processing.fifo"
      raw_message_delivery = true
    }
  ]

  tags = {
    Environment = "production"
    Type        = "fifo"
  }
}
```

### SNS Topic with KMS Encryption

```hcl
module "encrypted_sns_topic" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sns"

  name              = "secure-notifications"
  display_name      = "Secure Notifications"
  kms_master_key_id = "alias/sns-encryption-key"
  
  subscriptions = [
    {
      protocol = "sqs"
      endpoint = "arn:aws:sqs:us-east-1:123456789012:secure-queue"
    }
  ]

  tags = {
    Environment = "production"
    Security    = "encrypted"
  }
}
```

### SNS Topic with Delivery Feedback

```hcl
module "sns_with_feedback" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sns"

  name         = "notification-with-feedback"
  display_name = "Notifications with Feedback"
  
  # SQS delivery feedback
  sqs_success_feedback_role_arn     = "arn:aws:iam::123456789012:role/sns-feedback-role"
  sqs_success_feedback_sample_rate  = 100
  sqs_failure_feedback_role_arn     = "arn:aws:iam::123456789012:role/sns-feedback-role"
  
  # Lambda delivery feedback
  lambda_success_feedback_role_arn    = "arn:aws:iam::123456789012:role/sns-feedback-role"
  lambda_success_feedback_sample_rate = 50
  lambda_failure_feedback_role_arn    = "arn:aws:iam::123456789012:role/sns-feedback-role"

  subscriptions = [
    {
      protocol = "sqs"
      endpoint = "arn:aws:sqs:us-east-1:123456789012:notification-queue"
    }
  ]

  tags = {
    Environment = "production"
    Monitoring  = "enabled"
  }
}
```

## Terragrunt Usage

When using with Terragrunt, create a `terragrunt.hcl` file in your environment:

```hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sns"
}

inputs = {
  name         = "my-app-notifications"
  display_name = "My App Notifications"
  
  subscriptions = [
    {
      protocol = "sqs"
      endpoint = dependency.sqs.outputs.queue_arn
      raw_message_delivery = true
    }
  ]

  tags = {
    Environment = "production"
    Application = "my-app"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.4.0 |
| aws | >= 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name of the SNS topic | `string` | n/a | yes |
| display_name | Display name for the SNS topic | `string` | `null` | no |
| policy | The JSON policy for the SNS topic | `string` | `null` | no |
| delivery_policy | The JSON delivery policy for the SNS topic | `string` | `null` | no |
| fifo_topic | Whether the topic is FIFO | `bool` | `false` | no |
| content_based_deduplication | Whether to enable content-based deduplication for FIFO topics | `bool` | `false` | no |
| kms_master_key_id | KMS key ID for encryption | `string` | `null` | no |
| subscriptions | List of subscriptions for the SNS topic | `list(object)` | `[]` | no |
| tags | Tags to apply to the SNS topic | `map(string)` | `{}` | no |

### Subscription Object

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| protocol | The protocol to use (sqs, lambda, email, etc.) | `string` | n/a | yes |
| endpoint | The endpoint to deliver messages to | `string` | n/a | yes |
| endpoint_auto_confirms | Whether the endpoint auto confirms | `bool` | `false` | no |
| confirmation_timeout_in_minutes | Timeout for confirmation in minutes | `number` | `1` | no |
| filter_policy | JSON filter policy for the subscription | `string` | `null` | no |
| raw_message_delivery | Whether to deliver raw messages | `bool` | `false` | no |
| delivery_policy | JSON delivery policy for the subscription | `string` | `null` | no |
| redrive_policy | JSON redrive policy for the subscription | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| topic_arn | ARN of the SNS topic |
| topic_name | Name of the SNS topic |
| topic_id | ID of the SNS topic |
| topic_owner | AWS account ID of the topic owner |
| subscriptions | Map of subscription information |

## Examples

Check the examples above for common use cases including:
- Basic SNS topic creation
- SNS with multiple subscription types
- FIFO topic configuration
- KMS encryption setup
- Delivery feedback configuration