# AWS MSK (Managed Streaming for Apache Kafka) Terraform Module

A comprehensive, reusable, and flexible multi-tenant AWS MSK Terraform module that provides a complete solution for deploying and managing Apache Kafka clusters on AWS.

## Features

- **Multi-tenant Support**: Deploy multiple MSK clusters with consistent naming conventions
- **Security First**: Encryption at rest and in transit, multiple authentication methods, VPC integration
- **Comprehensive Monitoring**: CloudWatch integration, Prometheus metrics (JMX, Node Exporter)
- **Flexible Logging**: Support for CloudWatch Logs, Kinesis Data Firehose, and S3
- **Cost Optimization**: Environment-specific configurations and instance sizing
- **Production Ready**: Auto-scaling, backup, monitoring, and security best practices
- **Backward Compatibility**: Supports legacy single-cluster configurations

## Usage

### Basic Single Cluster

```hcl
module "msk" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/msk"

  cluster_name           = "my-kafka-cluster"
  kafka_version         = "3.4.0"
  number_of_broker_nodes = 3
  instance_type         = "kafka.m5.large"
  client_subnets        = ["subnet-12345", "subnet-67890", "subnet-abcdef"]
  
  master_prefix = "dev"
  
  tags = {
    Environment = "development"
    Project     = "data-platform"
  }
}
```

### Multi-Cluster Configuration

```hcl
module "msk" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/msk"

  master_prefix = "prod"

  msk_clusters = {
    "events-cluster" = {
      kafka_version          = "3.4.0"
      number_of_broker_nodes = 6
      instance_type          = "kafka.m5.xlarge"
      ebs_volume_size        = 2000
      client_subnets         = ["subnet-12345", "subnet-67890", "subnet-abcdef"]
      security_groups        = ["sg-existing123"]
      
      encryption_config = {
        encryption_in_transit_client_broker = "TLS"
        encryption_in_transit_in_cluster    = true
        encryption_at_rest_kms_key_id      = "alias/msk-key"
      }
      
      monitoring_config = {
        enhanced_monitoring   = "PER_TOPIC_PER_BROKER"
        jmx_exporter_enabled = true
        node_exporter_enabled = true
      }
      
      logging_config = {
        cloudwatch_logs_enabled = true
        s3_logs_enabled        = true
        s3_logs_bucket         = "my-kafka-logs"
        s3_logs_prefix         = "events-cluster/"
      }
      
      client_authentication = {
        sasl_iam_enabled = true
        sasl_scram_enabled = true
        sasl_scram_secret_association_arns = [
          "arn:aws:secretsmanager:us-east-1:123456789012:secret:AmazonMSK_kafka-user-1234"
        ]
      }
      
      configuration = {
        name = "events-cluster-config"
        description = "Custom configuration for events cluster"
        server_properties = {
          "auto.create.topics.enable" = "false"
          "default.replication.factor" = "3"
          "min.insync.replicas" = "2"
          "num.partitions" = "3"
          "log.retention.hours" = "168"
        }
      }
      
      tags = {
        Purpose = "event-streaming"
        Criticality = "high"
      }
    }
    
    "analytics-cluster" = {
      kafka_version          = "3.4.0"
      number_of_broker_nodes = 3
      instance_type          = "kafka.m5.large"
      ebs_volume_size        = 1000
      client_subnets         = ["subnet-12345", "subnet-67890", "subnet-abcdef"]
      
      encryption_config = {
        encryption_in_transit_client_broker = "TLS"
        encryption_in_transit_in_cluster    = true
      }
      
      monitoring_config = {
        enhanced_monitoring = "PER_BROKER"
      }
      
      logging_config = {
        cloudwatch_logs_enabled = true
      }
      
      client_authentication = {
        sasl_iam_enabled = true
      }
      
      tags = {
        Purpose = "analytics"
        Criticality = "medium"
      }
    }
  }

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

### Development Environment Configuration

```hcl
module "msk_dev" {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/msk"

  master_prefix = "dev"

  msk_clusters = {
    "dev-kafka" = {
      kafka_version          = "3.4.0"
      number_of_broker_nodes = 3
      instance_type          = "kafka.t3.small"  # Cost-optimized for dev
      ebs_volume_size        = 100              # Minimal storage for dev
      client_subnets         = var.private_subnet_ids
      
      encryption_config = {
        encryption_in_transit_client_broker = "TLS_PLAINTEXT"  # More flexible for dev
        encryption_in_transit_in_cluster    = false           # Reduced overhead for dev
      }
      
      monitoring_config = {
        enhanced_monitoring = "DEFAULT"  # Basic monitoring for cost optimization
      }
      
      client_authentication = {
        unauthenticated_enabled = true  # Simplified auth for development
      }
      
      tags = {
        Environment = "development"
        AutoShutdown = "true"
      }
    }
  }
}
```

## Security Best Practices

This module implements AWS MSK security best practices:

### Encryption
- **At Rest**: Uses customer-managed KMS keys by default
- **In Transit**: TLS encryption between clients and brokers
- **Inter-Broker**: TLS encryption within cluster

### Authentication
- **SASL/SCRAM**: Username/password authentication via AWS Secrets Manager
- **SASL/IAM**: IAM-based authentication for fine-grained access control
- **mTLS**: Certificate-based authentication
- **Flexible**: Supports multiple authentication methods simultaneously

### Network Security
- **VPC Integration**: Clusters deployed in private subnets
- **Security Groups**: Automatic creation with least-privilege rules
- **Network Isolation**: No internet access for broker nodes

### Access Control
- **IAM Integration**: Native IAM policies for Kafka operations
- **Resource-based Policies**: Fine-grained access control
- **Audit Logging**: CloudTrail integration for API calls

## Monitoring and Observability

### CloudWatch Integration
- Enhanced monitoring levels (DEFAULT, PER_BROKER, PER_TOPIC_PER_BROKER, PER_TOPIC_PER_PARTITION)
- Custom CloudWatch dashboards
- Automated alerting on key metrics

### Prometheus Metrics
- JMX Exporter for Kafka broker metrics
- Node Exporter for system-level metrics
- Compatible with Prometheus and Grafana

### Logging
- **CloudWatch Logs**: Centralized log management
- **Kinesis Data Firehose**: Stream logs to data lake
- **S3**: Cost-effective log archival

## Cost Optimization

### Instance Types
- **Development**: `kafka.t3.small` for cost-effective testing
- **Production**: `kafka.m5.large` and above for performance
- **Memory-intensive**: `kafka.r5.*` series for high-throughput workloads

### Storage Optimization
- Right-sized EBS volumes (1 GB to 16 TB)
- Tiered storage support for cost-effective data retention

### Environment-specific Configurations
- Reduced monitoring and logging for development
- Simplified authentication for non-production environments
- Auto-shutdown capabilities for development clusters

## Terragrunt Project Structure

This MSK module follows the standard terragrunt catalog pattern used throughout the project:

```
terragrunt-catalogs/
├── catalogs/
│   ├── modules/
│   │   └── msk/                    # This MSK module
│   │       ├── main.tf
│   │       ├── variables.tf
│   │       ├── outputs.tf
│   │       ├── locals.tf
│   │       ├── versions.tf
│   │       └── README.md
│   └── units/
│       └── msk/
│           └── terragrunt.hcl      # Unit configuration for reuse
└── terragrunt-multi-tenant/
    └── [environment]/
        └── [region]/
            └── [env]/
                └── terragrunt.stack.hcl  # Stack configuration
```

## Multi-Tenant Usage with Terragrunt

### 1. Stack Configuration (terragrunt.stack.hcl)

Add MSK to your terragrunt stack configuration:

```hcl
# File: terragrunt-multi-tenant/nonprod/ap-southeast-1/dev/terragrunt.stack.hcl

locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  env               = local.environment_vars.locals
  aws_region        = local.region_vars.locals.aws_region
  assume_role       = local.account_vars.locals.assume_role
  sub_env           = "dev"
  account_id        = local.account_vars.locals.aws_account_id
}

unit "msk" {
  path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-msk"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/msk"
  
  values = {
    # Global MSK configuration
    create_msk    = true
    master_prefix = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}"
    aws_region    = local.aws_region
    assume_role   = local.assume_role
    tags          = local.env.tags
    
    # VPC Dependencies (reference from VPC unit)
    vpc_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vpc"
    
    # Multiple MSK clusters configuration - Environment specific
    msk_clusters = {
      # Application Events Cluster
      "app-events" = {
        kafka_version          = "3.4.0"
        number_of_broker_nodes = 3
        instance_type          = "kafka.t3.small"  # Cost-optimized for dev
        ebs_volume_size        = 100               # Minimal storage for dev
        
        encryption_config = {
          encryption_in_transit_client_broker = "TLS_PLAINTEXT"  # Dev flexibility
          encryption_in_transit_in_cluster    = false            # Reduced overhead
        }
        
        monitoring_config = {
          enhanced_monitoring = "DEFAULT"  # Basic monitoring for cost
        }
        
        logging_config = {
          cloudwatch_logs_enabled = true
        }
        
        client_authentication = {
          unauthenticated_enabled = true  # Simplified for dev
        }
        
        tags = {
          Purpose     = "Application Events - Dev"
          Environment = local.sub_env
          CostCenter  = "Development"
        }
      }
      
      # Analytics Cluster  
      "analytics" = {
        kafka_version          = "3.4.0"
        number_of_broker_nodes = 3
        instance_type          = "kafka.t3.small"
        ebs_volume_size        = 50
        
        encryption_config = {
          encryption_in_transit_client_broker = "TLS_PLAINTEXT"
          encryption_in_transit_in_cluster    = false
        }
        
        monitoring_config = {
          enhanced_monitoring = "DEFAULT"
        }
        
        client_authentication = {
          unauthenticated_enabled = true
        }
        
        tags = {
          Purpose     = "Analytics Pipeline - Dev"
          Environment = local.sub_env
          CostCenter  = "Development"
        }
      }
    }
  }
}

# Other units...
unit "vpc" {
  path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vpc"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/vpc"
  # ... vpc configuration
}
```

### 2. Production Environment Configuration

```hcl
# File: terragrunt-multi-tenant/prod/ap-southeast-1/prod/terragrunt.stack.hcl

unit "msk" {
  path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-msk"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/msk"
  
  values = {
    create_msk    = true
    master_prefix = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}"
    
    msk_clusters = {
      # High-Performance Events Cluster
      "events-cluster" = {
        kafka_version          = "3.4.0"
        number_of_broker_nodes = 6
        instance_type          = "kafka.m5.xlarge"
        ebs_volume_size        = 2000
        
        encryption_config = {
          encryption_in_transit_client_broker = "TLS"
          encryption_in_transit_in_cluster    = true
          encryption_at_rest_kms_key_id      = "alias/msk-prod-key"
        }
        
        monitoring_config = {
          enhanced_monitoring   = "PER_TOPIC_PER_BROKER"
          jmx_exporter_enabled = true
          node_exporter_enabled = true
        }
        
        logging_config = {
          cloudwatch_logs_enabled = true
          s3_logs_enabled        = true
          s3_logs_bucket         = "prod-kafka-logs"
          s3_logs_prefix         = "events-cluster/"
        }
        
        client_authentication = {
          sasl_iam_enabled = true
          sasl_scram_enabled = true
        }
        
        configuration = {
          name = "prod-events-config"
          server_properties = {
            "auto.create.topics.enable" = "false"
            "default.replication.factor" = "3"
            "min.insync.replicas" = "2"
            "log.retention.hours" = "168"
          }
        }
        
        tags = {
          Purpose     = "Production Events"
          Criticality = "High"
          Environment = "production"
        }
      }
    }
  }
}
```

### 3. Multi-Region Deployment

```hcl
# File: terragrunt-multi-tenant/prod/us-west-2/prod/terragrunt.stack.hcl

unit "msk" {
  path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-msk-west"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/msk"
  
  values = {
    master_prefix = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-west"
    
    msk_clusters = {
      "disaster-recovery" = {
        kafka_version          = "3.4.0"
        number_of_broker_nodes = 3
        instance_type          = "kafka.m5.large"
        
        # Cross-region replication ready
        encryption_config = {
          encryption_in_transit_client_broker = "TLS"
          encryption_in_transit_in_cluster    = true
        }
        
        tags = {
          Purpose = "Disaster Recovery"
          Region  = "us-west-2"
        }
      }
    }
  }
}
```

### 4. Tenant-Specific Configurations

```hcl
# File: terragrunt-multi-tenant/nonprod/ap-southeast-1/dev/terragrunt.stack.hcl

locals {
  # Tenant-specific configurations
  tenant_configs = {
    tenant_a = {
      cluster_prefix = "tenant-a"
      instance_type  = "kafka.t3.small"
      storage_size   = 100
    }
    tenant_b = {
      cluster_prefix = "tenant-b" 
      instance_type  = "kafka.t3.medium"
      storage_size   = 200
    }
  }
}

unit "msk" {
  path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-msk"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/msk"
  
  values = {
    master_prefix = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}"
    
    # Generate clusters for each tenant
    msk_clusters = {
      for tenant_key, tenant_config in local.tenant_configs : 
      "${tenant_config.cluster_prefix}-events" => {
        kafka_version          = "3.4.0"
        number_of_broker_nodes = 3  
        instance_type          = tenant_config.instance_type
        ebs_volume_size        = tenant_config.storage_size
        
        client_authentication = {
          sasl_iam_enabled = true
        }
        
        tags = merge(local.env.tags, {
          Tenant      = tenant_key
          TenantType  = "isolated"
          Environment = local.sub_env
        })
      }
    }
  }
}
```

## Deployment Commands

### Deploy MSK Stack
```bash
cd terragrunt-multi-tenant/nonprod/ap-southeast-1/dev
terragrunt stack run plan   # Review changes
terragrunt stack run apply  # Deploy infrastructure
```

### Deploy Specific Unit
```bash
cd terragrunt-multi-tenant/nonprod/ap-southeast-1/dev
terragrunt stack run plan -target=unit.msk
terragrunt stack run apply -target=unit.msk
```

### Cross-Environment Deployment
```bash
# Deploy to dev
cd terragrunt-multi-tenant/nonprod/ap-southeast-1/dev
terragrunt stack run apply

# Deploy to staging  
cd terragrunt-multi-tenant/nonprod/ap-southeast-1/sit
terragrunt stack run apply

# Deploy to production
cd terragrunt-multi-tenant/prod/ap-southeast-1/prod
terragrunt stack run apply
```

## Module Structure

```
msk/
├── main.tf              # MSK cluster and related resources
├── variables.tf         # Input variables with validation  
├── outputs.tf          # Module outputs
├── locals.tf           # Local computations and naming logic
├── versions.tf         # Provider version constraints
└── README.md           # This documentation
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 5.0 |

## Providers

| Name | Version |
|------|---------|
| aws | >= 5.0 |

## Resources

| Name | Type |
|------|------|
| [aws_msk_cluster.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/msk_cluster) | resource |
| [aws_msk_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/msk_configuration) | resource |
| [aws_msk_scram_secret_association.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/msk_scram_secret_association) | resource |
| [aws_security_group.msk](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_kms_key.msk](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_kms_alias.msk](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_cloudwatch_log_group.msk](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| create_msk | Controls if MSK resources should be created | `bool` | `true` | no |
| master_prefix | Master prefix for naming convention | `string` | `""` | no |
| msk_clusters | Map of MSK cluster configurations | `map(object)` | `{}` | no |
| cluster_name | Name of the MSK cluster (legacy support) | `string` | `""` | no |
| kafka_version | Specify the desired Kafka software version | `string` | `"3.4.0"` | no |
| number_of_broker_nodes | The desired total number of broker nodes | `number` | `3` | no |
| instance_type | Specify the instance type for kafka brokers | `string` | `"kafka.m5.large"` | no |
| client_subnets | A list of subnets to connect to in client VPC | `list(string)` | `[]` | no |
| tags | A map of tags to assign to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_arn | Amazon Resource Name (ARN) of the MSK cluster |
| cluster_name | MSK cluster name |
| bootstrap_brokers_tls | TLS connection host:port pairs |
| bootstrap_brokers_sasl_scram | SASL/SCRAM connection host:port pairs |
| bootstrap_brokers_sasl_iam | SASL/IAM connection host:port pairs |
| zookeeper_connect_string_tls | TLS Zookeeper connection string |
| security_group_id | ID of the security group created for MSK clusters |
| configuration_arn | ARN of the configuration |
| kms_key_arn | ARN of the KMS key used by MSK clusters |

## Examples

See the `Usage` section above for comprehensive examples covering:
- Basic single cluster deployment
- Multi-cluster configuration
- Development environment setup
- Production security configuration
- Custom server properties
- Monitoring and logging setup

## Security Considerations

1. **Always use encryption**: Enable both at-rest and in-transit encryption
2. **Use private subnets**: Deploy clusters in private subnets only
3. **Implement proper authentication**: Use SASL/IAM or SASL/SCRAM, avoid unauthenticated access in production
4. **Follow least privilege**: Create minimal security group rules
5. **Use customer-managed KMS keys**: Better control over encryption keys
6. **Enable audit logging**: Use CloudTrail to monitor API calls
7. **Regular security updates**: Keep Kafka version updated

## Troubleshooting

### Common Issues

1. **Subnet Configuration**: Ensure subnets are in different AZs for Multi-AZ deployment
2. **Security Groups**: Verify security group rules allow required ports (9092-9098, 2181)
3. **KMS Permissions**: Ensure IAM roles have necessary KMS permissions
4. **Secret Manager**: For SASL/SCRAM, ensure secrets are properly configured

### Validation Errors

The module includes comprehensive validation to catch common configuration errors:
- Minimum 3 broker nodes for Multi-AZ
- Valid instance types and Kafka versions
- EBS volume size limits
- Authentication method combinations

## Contributing

When contributing to this module:
1. Follow the existing code style and patterns
2. Add appropriate variable validation
3. Update documentation for new features
4. Include examples for new functionality
5. Test with multiple cluster configurations

## License

This module is maintained by the DevOps team and follows company security and compliance standards.