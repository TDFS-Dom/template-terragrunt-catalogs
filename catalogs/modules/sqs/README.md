# SQS Terraform Module

This module creates an Amazon Simple Queue Service (SQS) queue with optional dead letter queue and comprehensive configuration options.

## Features

- Standard and FIFO SQS queues
- Dead letter queue support
- KMS encryption and SQS-managed SSE
- Configurable visibility timeout and message retention
- Flexible queue policies
- Content-based deduplication for FIFO queues

## Usage

### Basic SQS Queue

```hcl
module "sqs_queue" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sqs"

  name = "my-application-queue"
  
  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

### SQS Queue with Dead Letter Queue

```hcl
module "sqs_with_dlq" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sqs"

  name                      = "order-processing-queue"
  visibility_timeout_seconds = 60
  message_retention_seconds = 1209600  # 14 days
  
  dead_letter_queue = {
    name              = "order-processing-dlq"
    max_receive_count = 3
    message_retention_seconds = 1209600  # 14 days
  }

  tags = {
    Environment = "production"
    Service     = "orders"
  }
}
```

### FIFO SQS Queue

```hcl
module "fifo_sqs_queue" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sqs"

  name                        = "order-updates.fifo"
  fifo_queue                  = true
  content_based_deduplication = true
  deduplication_scope         = "messageGroup"
  fifo_throughput_limit       = "perMessageGroupId"
  
  dead_letter_queue = {
    name              = "order-updates-dlq.fifo"
    max_receive_count = 5
  }

  tags = {
    Environment = "production"
    Type        = "fifo"
  }
}
```

### SQS Queue with KMS Encryption

```hcl
module "encrypted_sqs_queue" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sqs"

  name                              = "secure-message-queue"
  kms_master_key_id                 = "alias/sqs-encryption-key"
  kms_data_key_reuse_period_seconds = 300
  
  dead_letter_queue = {
    name                              = "secure-message-dlq"
    max_receive_count                 = 3
    kms_master_key_id                 = "alias/sqs-encryption-key"
    kms_data_key_reuse_period_seconds = 300
  }

  tags = {
    Environment = "production"
    Security    = "encrypted"
  }
}
```

### SQS Queue with Custom Configuration

```hcl
module "custom_sqs_queue" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sqs"

  name                       = "batch-processing-queue"
  delay_seconds              = 30
  max_message_size           = 262144  # 256 KB
  message_retention_seconds  = 604800  # 7 days
  receive_wait_time_seconds  = 20      # Long polling
  visibility_timeout_seconds = 300     # 5 minutes
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sqs:SendMessage"
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = "123456789012"
          }
        }
      }
    ]
  })

  tags = {
    Environment = "production"
    Purpose     = "batch-processing"
  }
}
```

### SQS Queue with SQS-Managed SSE

```hcl
module "sse_sqs_queue" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sqs"

  name                    = "sse-managed-queue"
  sqs_managed_sse_enabled = true
  
  dead_letter_queue = {
    name                    = "sse-managed-dlq"
    max_receive_count       = 3
    sqs_managed_sse_enabled = true
  }

  tags = {
    Environment = "production"
    Encryption  = "sqs-managed"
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
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/sqs"
}

inputs = {
  name                      = "my-app-queue"
  visibility_timeout_seconds = 30
  message_retention_seconds = 345600  # 4 days
  
  dead_letter_queue = {
    name              = "my-app-dlq"
    max_receive_count = 5
  }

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
| name | Name of the SQS queue | `string` | n/a | yes |
| delay_seconds | The time in seconds that the delivery of all messages in the queue will be delayed | `number` | `0` | no |
| max_message_size | The limit of how many bytes a message can contain before Amazon SQS rejects it | `number` | `262144` | no |
| message_retention_seconds | The number of seconds Amazon SQS retains a message | `number` | `345600` | no |
| receive_wait_time_seconds | The time for which a ReceiveMessage call will wait for a message to arrive | `number` | `0` | no |
| visibility_timeout_seconds | The visibility timeout for the queue | `number` | `30` | no |
| redrive_policy | The JSON policy to set up the Dead Letter Queue | `string` | `null` | no |
| redrive_allow_policy | The JSON policy to set up the Dead Letter Queue redrive permission | `string` | `null` | no |
| fifo_queue | Whether the queue is FIFO | `bool` | `false` | no |
| content_based_deduplication | Whether to enable content-based deduplication for FIFO queues | `bool` | `false` | no |
| deduplication_scope | Specifies whether message deduplication occurs at the message group or queue level | `string` | `null` | no |
| fifo_throughput_limit | Specifies whether the FIFO queue throughput quota applies to the entire queue or per message group | `string` | `null` | no |
| kms_master_key_id | The ID of an AWS-managed customer master key (CMK) for Amazon SQS | `string` | `null` | no |
| kms_data_key_reuse_period_seconds | The length of time, in seconds, for which Amazon SQS can reuse a data key | `number` | `300` | no |
| sqs_managed_sse_enabled | Whether to enable server-side encryption using SQS owned encryption keys | `bool` | `false` | no |
| policy | The JSON policy for the SQS queue | `string` | `null` | no |
| dead_letter_queue | Configuration for dead letter queue | `object` | `null` | no |
| tags | Tags to apply to the SQS queue | `map(string)` | `{}` | no |

### Dead Letter Queue Object

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name of the dead letter queue | `string` | n/a | yes |
| max_receive_count | Maximum number of receives before moving to DLQ | `number` | n/a | yes |
| delay_seconds | The time in seconds that the delivery of all messages in the DLQ will be delayed | `number` | `0` | no |
| max_message_size | The limit of how many bytes a message can contain in the DLQ | `number` | `262144` | no |
| message_retention_seconds | The number of seconds the DLQ retains a message | `number` | `1209600` | no |
| receive_wait_time_seconds | The time for which a ReceiveMessage call will wait for a message in the DLQ | `number` | `0` | no |
| visibility_timeout_seconds | The visibility timeout for the DLQ | `number` | `30` | no |
| kms_master_key_id | KMS key ID for DLQ encryption | `string` | `null` | no |
| kms_data_key_reuse_period_seconds | KMS data key reuse period for DLQ | `number` | `300` | no |
| sqs_managed_sse_enabled | Whether to enable SQS-managed SSE for DLQ | `bool` | `false` | no |
| policy | The JSON policy for the DLQ | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| queue_arn | ARN of the SQS queue |
| queue_id | ID of the SQS queue |
| queue_name | Name of the SQS queue |
| queue_url | URL of the SQS queue |
| dead_letter_queue_arn | ARN of the dead letter queue |
| dead_letter_queue_id | ID of the dead letter queue |
| dead_letter_queue_name | Name of the dead letter queue |
| dead_letter_queue_url | URL of the dead letter queue |

## Examples

Check the examples above for common use cases including:
- Basic SQS queue creation
- Dead letter queue configuration
- FIFO queue setup
- KMS and SQS-managed encryption
- Custom queue policies and configurations