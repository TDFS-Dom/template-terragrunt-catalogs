# DynamoDB Terraform Module

This module creates and manages DynamoDB tables with support for multiple tables, auto-scaling, and multi-tenant configurations.

## Features

- **Multiple Tables**: Create multiple DynamoDB tables in a single deployment
- **Multi-tenant Support**: Consistent naming conventions with tenant prefixes
- **Auto-scaling**: Support for table and GSI auto-scaling policies
- **Flexible Configuration**: Supports all DynamoDB features including streams, encryption, replicas
- **Backward Compatibility**: Maintains support for legacy single-table configurations

## Usage

### Multiple Tables Configuration

```hcl
dynamodb_tables = {
  # Users table
  users = {
    billing_mode = "PAY_PER_REQUEST"
    hash_key     = "user_id"
    attributes = [
      {
        name = "user_id"
        type = "S"
      },
      {
        name = "email"
        type = "S"
      }
    ]
    global_secondary_indexes = [
      {
        name            = "email-index"
        hash_key        = "email"
        projection_type = "ALL"
      }
    ]
    stream_enabled   = true
    stream_view_type = "NEW_AND_OLD_IMAGES"
    tags = {
      Purpose = "User management"
    }
  }
  
  # Orders table with provisioned billing and auto-scaling
  orders = {
    billing_mode   = "PROVISIONED"
    hash_key       = "order_id"
    range_key      = "created_at"
    read_capacity  = 5
    write_capacity = 5
    attributes = [
      {
        name = "order_id"
        type = "S"
      },
      {
        name = "created_at"
        type = "S"
      },
      {
        name = "user_id"
        type = "S"
      }
    ]
    global_secondary_indexes = [
      {
        name               = "user-orders-index"
        hash_key           = "user_id"
        range_key          = "created_at"
        projection_type    = "ALL"
        read_capacity      = 5
        write_capacity     = 5
        autoscaling = {
          read = {
            max_capacity = 100
            min_capacity = 5
            target_value = 70
          }
          write = {
            max_capacity = 100
            min_capacity = 5
            target_value = 70
          }
        }
      }
    ]
    autoscaling = {
      read = {
        max_capacity = 100
        min_capacity = 5
        target_value = 70
      }
      write = {
        max_capacity = 100
        min_capacity = 5
        target_value = 70
      }
    }
    point_in_time_recovery = true
    server_side_encryption = {
      enabled = true
    }
    tags = {
      Purpose = "Order management"
    }
  }
  
  # Sessions table with TTL
  sessions = {
    billing_mode = "PAY_PER_REQUEST"
    hash_key     = "session_id"
    attributes = [
      {
        name = "session_id"
        type = "S"
      }
    ]
    ttl = {
      attribute_name = "expires_at"
      enabled        = true
    }
    tags = {
      Purpose = "Session management"
    }
  }
}
```

### Legacy Single Table Configuration

```hcl
table_name     = "my-table"
billing_mode   = "PAY_PER_REQUEST"
hash_key       = "id"
stream_enabled = true
attributes = [
  {
    name = "id"  
    type = "S"
  }
]
```

## Multi-tenant Configuration

The module supports multi-tenant naming conventions:

```hcl
master_prefix = "tenant-a"  # Results in table names like "tenant-a-users", "tenant-a-orders"

# Disable prefix for custom naming
no_prefix_postfix_table_name = true  # Uses exact table names from configuration
```

## Variables

### Core Configuration
- `create_dynamodb` - Controls if DynamoDB resources should be created (default: true)
- `master_prefix` - Master prefix for naming convention
- `aws_region` - AWS region (default: us-east-1)
- `tags` - Common tags applied to all resources

### Multiple Tables
- `dynamodb_tables` - Map of table configurations (see example above)

### Legacy Single Table (backward compatibility)
- `table_name` - Name of the DynamoDB table
- `billing_mode` - PROVISIONED or PAY_PER_REQUEST
- `hash_key` - Hash key attribute name
- `range_key` - Range key attribute name (optional)
- All other single table configuration options

## Outputs

### Multiple Tables
- `table_names` - Map of table names by configuration key
- `table_arns` - Map of table ARNs by configuration key  
- `table_stream_arns` - Map of stream ARNs (for tables with streams enabled)
- `table_stream_labels` - Map of stream labels

### Legacy Single Table
- `table_name` - Single table name (for backward compatibility)
- `table_arn` - Single table ARN
- `table_stream_arn` - Single table stream ARN
- `table_stream_label` - Single table stream label

### Auto-scaling
- `autoscaling_policies` - Map of autoscaling policy ARNs

## Auto-scaling

Auto-scaling is supported for both tables and Global Secondary Indexes when using `PROVISIONED` billing mode:

```hcl
autoscaling = {
  read = {
    max_capacity = 100
    min_capacity = 5  
    target_value = 70  # Target utilization percentage
  }
  write = {
    max_capacity = 100
    min_capacity = 5
    target_value = 70
  }
}
```

## Global Secondary Indexes

Configure GSIs with optional auto-scaling:

```hcl
global_secondary_indexes = [
  {
    name               = "gsi-name"
    hash_key           = "gsi_hash_key"
    range_key          = "gsi_range_key"  # optional
    projection_type    = "ALL"  # or "KEYS_ONLY", "INCLUDE"
    non_key_attributes = ["attr1", "attr2"]  # required if projection_type is "INCLUDE"
    read_capacity      = 5   # required for PROVISIONED billing
    write_capacity     = 5   # required for PROVISIONED billing
    autoscaling = {          # optional
      read = {
        max_capacity = 100
        min_capacity = 5
        target_value = 70
      }
      write = {
        max_capacity = 100
        min_capacity = 5
        target_value = 70
      }
    }
  }
]
```

## Requirements

- Terraform >= 1.0
- AWS Provider >= 5.0