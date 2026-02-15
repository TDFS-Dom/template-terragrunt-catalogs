# RDS Terraform Module

This Terraform module provisions an Amazon RDS instance with comprehensive features including security groups, secrets management, monitoring, and automatic password rotation synchronization.

## Features

- ✅ **RDS Instance**: PostgreSQL, MySQL, or other supported engines
- ✅ **Security Groups**: Automatic creation with configurable rules
- ✅ **Secrets Management**: Application-friendly secrets with database connection details
- ✅ **Password Management**: AWS-managed secrets without auto-rotation
- ✅ **Monitoring**: CloudWatch logs, Performance Insights, Enhanced Monitoring
- ✅ **Backup & Recovery**: Automated backups with configurable retention
- ✅ **Encryption**: Storage and transit encryption with KMS
- ✅ **Subnet Groups**: Database subnet group management
- ✅ **Parameter Groups**: Custom database parameters
- ✅ **Option Groups**: Database-specific options (non-PostgreSQL)

## Architecture

```mermaid
graph TB
    A[RDS Instance] --> B[AWS RDS Secret]
    B --> C[Application Secret]
    D[Security Group] --> A
    E[Subnet Group] --> A
    F[Parameter Group] --> A
    G[KMS Key] --> A
    G --> B
    G --> C
```

## Quick Start

### Basic Usage

```hcl
module "rds" {
  source = "./modules/rds"

  # Basic Configuration
  identifier     = "my-postgres-db"
  engine         = "postgres"
  engine_version = "17.5"
  instance_class = "db.t4g.medium"
  
  # Database
  db_name  = "myapp"
  username = "postgres"
  
  # Network
  vpc_id                   = "vpc-12345678"
  create_db_security_group = true
  db_security_group_ingress_rules = [
    {
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      cidr_blocks = ["10.0.0.0/8"]
      description = "PostgreSQL access from VPC"
    }
  ]
  
  # Encryption
  storage_encrypted = true
  kms_key_id       = "arn:aws:kms:region:account:key/key-id"
  
  # Tags
  tags = {
    Environment = "production"
    Project     = "myapp"
  }
}
```

### Terragrunt Usage

```hcl
# terragrunt.hcl
terraform {
  source = "git::https://github.com/your-org/terraform-modules.git//rds"
}

inputs = {
  # Basic RDS Configuration
  identifier     = "myapp-prod-db"
  engine         = try(values.engine, "postgres")
  engine_version = try(values.engine_version, "17.5")
  instance_class = try(values.instance_class, "db.t4g.medium")
  
  # Database Configuration
  db_name  = try(values.db_name, "myapp")
  username = try(values.username, "postgres")
  
  # Security Group Configuration
  create_db_security_group = try(values.create_db_security_group, true)
  vpc_id = dependency.vpc.outputs.vpc_id
  db_security_group_ingress_rules = try(values.db_security_group_ingress_rules, [
    {
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "PostgreSQL access"
    }
  ])
  
  # Password Management
  manage_master_user_password = try(values.manage_master_user_password, true)
  manage_master_user_password_rotation = try(values.manage_master_user_password_rotation, false)
  
  # Secrets Manager
  create_db_connection_secret = try(values.create_db_connection_secret, true)
  
  # Monitoring (disabled by default)
  monitoring_interval = try(values.monitoring_interval, 0)
  performance_insights_enabled = try(values.performance_insights_enabled, false)
  create_monitoring_role = try(values.create_monitoring_role, false)
  
  # Tags
  tags = try(values.tags, {
    Environment = "production"
    Project     = "myapp"
    ManagedBy   = "terragrunt"
  })
}
```

## Secrets Management

### How It Works

1. **AWS RDS Secret**: RDS instance uses AWS-managed secret (without auto-rotation)
2. **Application Secret**: Separate secret with application-friendly structure containing all connection details
3. **Static Sync**: Application secret is created with the current RDS password and connection details

### Secret Structure (Application Secret)

```json
{
  "DB_USERNAME": "postgres",
  "DB_PASSWORD": "aws-managed-password",
  "DB_HOST": "myapp-prod-db.region.rds.amazonaws.com",
  "DB_PORT": 5432,
  "DB_NAME": "myapp",
  "DB_ENGINE": "postgres",
  "DB_ENDPOINT": "myapp-prod-db.region.rds.amazonaws.com:5432",
  "dbInstanceIdentifier": "myapp-prod-db"
}
```

### Usage in Applications

```python
import boto3
import json

# Get database connection details
secrets_client = boto3.client('secretsmanager')
response = secrets_client.get_secret_value(SecretId='myapp-prod-db-db-connection')
db_config = json.loads(response['SecretString'])

# Connect to database
connection_string = f"postgresql://{db_config['DB_USERNAME']}:{db_config['DB_PASSWORD']}@{db_config['DB_HOST']}:{db_config['DB_PORT']}/{db_config['DB_NAME']}"
```

### Password Management

The module uses AWS-managed secrets without automatic rotation:

- **AWS RDS Secret**: Automatically created by RDS when `manage_master_user_password = true`
- **Application Secret**: Contains structured database connection information
- **No Auto-Rotation**: Passwords remain static unless manually rotated
- **Manual Rotation**: Use AWS Console or CLI to rotate RDS secret if needed

## Security Group Configuration

### Allow Access from Specific CIDR Blocks

```hcl
db_security_group_ingress_rules = [
  {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8", "192.168.0.0/16"]
    description = "PostgreSQL access from private networks"
  }
]
```

### Allow Access from Security Groups

```hcl
db_security_group_ingress_rules = [
  {
    from_port                = 5432
    to_port                  = 5432
    protocol                 = "tcp"
    source_security_group_id = "sg-12345678"
    description              = "PostgreSQL access from application servers"
  }
]
```

### Public Access (⚠️ Not Recommended for Production)

```hcl
db_security_group_ingress_rules = [
  {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "PostgreSQL access from anywhere (development only)"
  }
]
```

## Monitoring Configuration

### Enable Enhanced Monitoring

```hcl
# Enable monitoring
monitoring_interval     = 60
create_monitoring_role  = true
monitoring_role_name    = "my-rds-monitoring-role"

# Enable Performance Insights
performance_insights_enabled          = true
performance_insights_retention_period = 7

# CloudWatch Logs
enabled_cloudwatch_logs_exports = ["postgresql"]
create_cloudwatch_log_group     = true
cloudwatch_log_group_retention_in_days = 30
```

## Backup Configuration

```hcl
# Backup settings
backup_retention_period = 7
backup_window          = "03:00-04:00"
skip_final_snapshot    = false
copy_tags_to_snapshot  = true

# Maintenance
maintenance_window         = "sun:04:00-sun:05:00"
auto_minor_version_upgrade = true
apply_immediately          = false
```

## Multi-AZ and High Availability

```hcl
# High availability
multi_az               = true
availability_zone      = null  # Let AWS choose
deletion_protection    = true

# Storage
allocated_storage     = 500
max_allocated_storage = 1000
storage_type         = "gp3"
storage_encrypted    = true
```

## Examples

### Development Environment

```hcl
module "dev_rds" {
  source = "./modules/rds"

  identifier     = "myapp-dev-db"
  engine         = "postgres"
  engine_version = "17.5"
  instance_class = "db.t4g.micro"
  
  db_name  = "myapp_dev"
  username = "postgres"
  
  # Development settings
  multi_az               = false
  deletion_protection    = false
  skip_final_snapshot    = true
  publicly_accessible    = true
  
  # Minimal monitoring
  monitoring_interval           = 0
  performance_insights_enabled = false
  
  # Simple security (development only)
  create_db_security_group = true
  vpc_id = var.vpc_id
  db_security_group_ingress_rules = [
    {
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Development access"
    }
  ]
}
```

### Production Environment

```hcl
module "prod_rds" {
  source = "./modules/rds"

  identifier     = "myapp-prod-db"
  engine         = "postgres"
  engine_version = "17.5"
  instance_class = "db.r6g.xlarge"
  
  db_name  = "myapp_prod"
  username = "postgres"
  
  # Production settings
  multi_az            = true
  deletion_protection = true
  publicly_accessible = false
  
  # Storage
  allocated_storage     = 1000
  max_allocated_storage = 5000
  storage_type         = "gp3"
  storage_encrypted    = true
  kms_key_id           = var.kms_key_arn
  
  # Backup
  backup_retention_period = 30
  backup_window          = "03:00-04:00"
  skip_final_snapshot    = false
  
  # Monitoring
  monitoring_interval           = 60
  performance_insights_enabled = true
  create_monitoring_role       = true
  
  # Security
  create_db_security_group = true
  vpc_id = var.vpc_id
  db_security_group_ingress_rules = [
    {
      from_port                = 5432
      to_port                  = 5432
      protocol                 = "tcp"
      source_security_group_id = var.app_security_group_id
      description              = "Application access"
    }
  ]
  
  # Password management
  manage_master_user_password = true
  manage_master_user_password_rotation = false
  
  tags = {
    Environment = "production"
    Project     = "myapp"
    Backup      = "required"
  }
}
```

## Key Input Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| identifier | The name of the RDS instance | `string` | n/a | yes |
| engine | Database engine | `string` | `"postgres"` | no |
| engine_version | Engine version | `string` | `"17.5"` | no |
| instance_class | RDS instance class | `string` | `"db.t4g.medium"` | no |
| allocated_storage | Allocated storage in GB | `number` | `500` | no |
| db_name | Database name | `string` | `null` | no |
| username | Master username | `string` | `"postgres"` | no |
| password | Master password (if not using managed password) | `string` | `null` | no |
| vpc_id | VPC ID for security group | `string` | `null` | no |
| create_db_security_group | Create database security group | `bool` | `false` | no |
| db_security_group_ingress_rules | Security group ingress rules | `list(object)` | `[]` | no |
| manage_master_user_password | Use AWS managed password | `bool` | `false` | no |
| create_db_connection_secret | Create application secret | `bool` | `true` | no |
| monitoring_interval | Enhanced monitoring interval | `number` | `0` | no |
| performance_insights_enabled | Enable Performance Insights | `bool` | `false` | no |
| backup_retention_period | Backup retention in days | `number` | `7` | no |
| multi_az | Enable Multi-AZ | `bool` | `false` | no |
| storage_encrypted | Enable storage encryption | `bool` | `true` | no |
| kms_key_id | KMS key for encryption | `string` | `null` | no |

## Key Outputs

| Name | Description |
|------|-------------|
| db_instance_endpoint | RDS instance endpoint |
| db_instance_address | RDS instance address |
| db_instance_port | RDS instance port |
| db_instance_identifier | RDS instance identifier |
| db_instance_arn | RDS instance ARN |
| db_connection_secret_arn | Application secret ARN |
| db_connection_secret_name | Application secret name |
| db_security_group_id | Security group ID |
| db_subnet_group_id | Subnet group ID |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 5.0 |
| random | >= 3.1 |
| archive | >= 2.0 |

## Resources Created

### Core RDS Resources
- `aws_db_instance` - RDS database instance
- `aws_db_subnet_group` - Database subnet group (optional)
- `aws_db_parameter_group` - Database parameter group (optional)
- `aws_db_option_group` - Database option group (optional, non-PostgreSQL)

### Security Resources
- `aws_security_group` - Database security group (optional)
- `aws_security_group_rule` - Security group ingress/egress rules

### Secrets Management Resources
- `aws_secretsmanager_secret` - Application database secret
- `aws_secretsmanager_secret_version` - Secret version with connection details

### Password Rotation Sync Resources (if enabled)
- `aws_lambda_function` - Password sync Lambda function
- `aws_iam_role` - Lambda execution role
- `aws_iam_role_policy` - Lambda secrets access policy
- `aws_iam_role_policy_attachment` - Basic execution role attachment
- `aws_cloudwatch_event_rule` (3x) - EventBridge rules:
  - Primary: Secrets Manager rotation events
  - Alternative: RDS configuration change events  
  - Scheduled: Backup sync every 6 hours
- `aws_cloudwatch_event_target` (3x) - EventBridge targets for Lambda
- `aws_lambda_permission` (3x) - EventBridge invoke permissions

### Monitoring Resources (optional)
- `aws_cloudwatch_log_group` - CloudWatch log groups for database logs
- `aws_iam_role` - Enhanced monitoring role

## Cost Considerations

### Base Costs
- **RDS Instance**: Based on instance class and hours
- **Storage**: GP3/GP2 storage costs
- **Backup Storage**: Free up to allocated storage size
- **Data Transfer**: Outbound data transfer charges

### Optional Costs
- **Performance Insights**: $0.02 per vCPU per hour (if enabled)
- **Enhanced Monitoring**: CloudWatch metrics charges
- **Secrets Manager**: $0.40 per secret per month + API calls
- **Lambda**: Pay per invocation for password sync
- **KMS**: Key usage charges for encryption

### Cost Optimization Tips
- Use `db.t4g` burstable instances for development
- Disable monitoring for non-production environments
- Set appropriate backup retention periods
- Use `gp3` storage for better price/performance

## Security Best Practices

1. **Network Security**
   - Always use security groups with specific rules
   - Avoid `0.0.0.0/0` in production
   - Use VPC endpoints when possible

2. **Encryption**
   - Enable storage encryption with customer-managed KMS keys
   - Use encryption in transit
   - Encrypt backups and snapshots

3. **Access Control**
   - Use IAM database authentication when possible
   - Implement least privilege access
   - Rotate passwords regularly

4. **Monitoring**
   - Enable CloudWatch logs
   - Set up CloudWatch alarms
   - Monitor for unusual access patterns

5. **Backup & Recovery**
   - Test backup restoration regularly
   - Use Multi-AZ for high availability
   - Enable deletion protection for production

## Troubleshooting

### Common Issues

1. **Subnet Group Errors**
   ```
   Error: DB Subnet Group doesn't exist
   ```
   - Ensure VPC has database subnets in multiple AZs
   - Check subnet group configuration

2. **Security Group Issues**
   ```
   Error: Cannot connect to database
   ```
   - Verify security group rules
   - Check VPC networking configuration
   - Confirm port settings

3. **Password Rotation Issues**
   ```
   Error: Lambda function failed
   ```
   - Check Lambda function logs in CloudWatch
   - Verify IAM permissions for Lambda
   - Ensure EventBridge rules are active (3 rules should exist)
   - Test Lambda function manually
   - Check if scheduled sync is working (runs every 6 hours)

4. **Storage Issues**
   ```
   Error: Not enough storage
   ```
   - Increase `allocated_storage`
   - Enable `max_allocated_storage` for auto-scaling

### Debugging Commands

```bash
# Check RDS instance status
aws rds describe-db-instances --db-instance-identifier myapp-prod-db

# Check RDS secret value
aws secretsmanager get-secret-value --secret-id $(aws rds describe-db-instances --db-instance-identifier myapp-prod-db --query 'DBInstances[0].MasterUserSecret.SecretArn' --output text)

# Check application secret value
aws secretsmanager get-secret-value --secret-id myapp-prod-db-db-connection

# Check Lambda function logs
aws logs describe-log-groups --log-group-name-prefix /aws/lambda/myapp-prod-db-secret-sync
aws logs describe-log-streams --log-group-name /aws/lambda/myapp-prod-db-secret-sync

# Check EventBridge rules
aws events list-rules --name-prefix myapp-prod-db

# Test Lambda function manually
aws lambda invoke --function-name myapp-prod-db-secret-sync --payload '{}' /tmp/lambda-response.json

# Check if passwords match between RDS and application secrets
aws secretsmanager get-secret-value --secret-id myapp-prod-db-db-connection --query 'SecretString' --output text | jq -r '.DB_PASSWORD'

# Test database connection
psql -h myapp-prod-db.region.rds.amazonaws.com -U postgres -d myapp_prod
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Update documentation
6. Submit a pull request

## License

This module is licensed under the MIT License. See LICENSE file for details.

## Support

For questions or issues:
- Create an issue in the repository
- Contact the DevOps team
- Check the troubleshooting section above