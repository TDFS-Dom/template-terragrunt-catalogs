include "root" {
  path = find_in_parent_folders("root.hcl")
}
# ---------------------------------------------------------------------------------------------------------------------
# Locals are named constants that are reusable within the configuration.
# ---------------------------------------------------------------------------------------------------------------------
terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/rds"
}
locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract the variables we need for easy access
  account_id = local.account_vars.locals.aws_account_id
 
  # Extract out common variables for reuse
  env = local.environment_vars.locals
}

dependency "kms" {
  config_path = values.kms_config_path
  mock_outputs = {
    key_arn = "arn:aws:kms:ap-southeast-1:904233129339:key/12345678-1234-1234-1234"
  }
}
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    database_subnet_group_name = "example"
    vpc_id = "vpc-12345678"
  }
}

inputs = {
  # Basic RDS Configuration
  identifier             = values.db_instance_identifier
  engine                 = try(values.engine, "postgres")
  engine_version         = try(values.engine_version, "17.5")
  family                 = try(values.family, "postgres17")
  major_engine_version   = try(values.major_engine_version, "17")
  instance_class         = try(values.instance_class, "db.t4g.medium")
  allocated_storage      = try(values.allocated_storage, 500)
  max_allocated_storage  = try(values.max_allocated_storage, null)
  
  # Database Configuration
  db_name                = try(values.db_name, "postgres")
  username               = try(values.username, "postgres")
  
  # Security Configuration
  storage_encrypted      = try(values.storage_encrypted, true)
  kms_key_id            = dependency.kms.outputs.key_arn
  
  # Password Management (AWS-managed secret without auto-rotation)
  manage_master_user_password = try(values.manage_master_user_password, true)
  manage_master_user_password_rotation = try(values.manage_master_user_password_rotation, false)
  master_user_password_rotation_automatically_after_days = try(values.master_user_password_rotation_automatically_after_days, null)
  
  # Network Configuration
  multi_az               = try(values.multi_az, false)
  publicly_accessible    = try(values.publicly_accessible, false)
  db_subnet_group_name   = dependency.vpc.outputs.database_subnet_group_name
  
  # Security Group Configuration
  create_db_security_group = try(values.create_db_security_group, true)
  vpc_id = dependency.vpc.outputs.vpc_id
  db_security_group_name = try(values.db_security_group_name, "${values.db_instance_identifier}-rds-sg")
  db_security_group_description = try(values.db_security_group_description, "Security group for RDS instance ${values.db_instance_identifier}")
  db_security_group_ingress_rules = try(values.db_security_group_ingress_rules, [
    {
      from_port                = try(values.db_port, 5432)
      to_port                  = try(values.db_port, 5432)
      protocol                 = "tcp"
      cidr_blocks              = ["0.0.0.0/0"]
      description              = "PostgreSQL access from anywhere (0.0.0.0/0)"
    }
  ])
  
  # Backup Configuration
  backup_retention_period = try(values.backup_retention_period, 7)
  backup_window          = try(values.backup_window, null)
  skip_final_snapshot    = try(values.skip_final_snapshot, true)
  copy_tags_to_snapshot  = try(values.copy_tags_to_snapshot, true)
  
  # Monitoring Configuration (disabled by default)
  monitoring_interval     = try(values.monitoring_interval, 0)
  performance_insights_enabled = try(values.performance_insights_enabled, false)
  performance_insights_retention_period = try(values.performance_insights_retention_period, 7)
  create_monitoring_role = try(values.create_monitoring_role, false)
  monitoring_role_name   = null
  
  # CloudWatch Logs
  enabled_cloudwatch_logs_exports = try(values.enabled_cloudwatch_logs_exports, ["postgresql"])
  create_cloudwatch_log_group = try(values.create_cloudwatch_log_group, true)
  cloudwatch_log_group_retention_in_days = try(values.cloudwatch_log_group_retention_in_days, 7)
  
  # Maintenance
  maintenance_window = try(values.maintenance_window, "sun:03:00-sun:04:00")
  auto_minor_version_upgrade = try(values.auto_minor_version_upgrade, true)
  allow_major_version_upgrade = try(values.allow_major_version_upgrade, false)
  apply_immediately = try(values.apply_immediately, false)
  
  # Secrets Manager (application-friendly secret with RDS password)
  create_db_connection_secret = try(values.create_db_connection_secret, true)
  
  # Protection
  deletion_protection = try(values.deletion_protection, false)
  delete_automated_backups = try(values.delete_automated_backups, true)
  
  # Tags
  tags = try(values.tags, merge(local.env.tags, {
    Name = values.db_instance_identifier
  }))
}