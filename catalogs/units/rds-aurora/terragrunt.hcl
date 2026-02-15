include "root" {
  path = find_in_parent_folders("root.hcl")
}
# ---------------------------------------------------------------------------------------------------------------------
# Locals are named constants that are reusable within the configuration.
# ---------------------------------------------------------------------------------------------------------------------
terraform {
  source = "../../../../../../catalogs/modules/rds-aurora"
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



dependency "eks" {
  config_path = "../eks-green/cluster"
  mock_outputs = {
    node_security_group_id = "sg-12345678901"
  }
}

# dependency "sns" {
#   config_path = "../sns/db"
#   mock_outputs = {
#     topic_arn = "arn:aws:sns:ap-southeast-1:111111111111:topic"
#   }
# }
# ---------------------------------------------------------------------------------------------------------------------
# MODULE PARAMETERS
# ---------------------------------------------------------------------------------------------------------------------
inputs = {
  aurora_postgresql = {
    name              = values.db_name
    engine            = "aurora-postgresql"
    engine_mode       = "serverlessv2"
    storage_encrypted = true


    vpc_id               = dependency.vpc.outputs.vpc_id
    db_subnet_group_name = dependency.vpc.outputs.database_subnet_group_name
    security_group_rules = {
      vpc_ingress = {
        cidr_blocks = dependency.vpc.outputs.private_subnets_cidr_blocks
      }
    }

    # Serverless v1 clusters do not support managed master user password
    manage_master_user_password = true
    master_password             = random_password.master.result

    monitoring_interval = 60

    preferred_maintenance_window = local.preferred_maintenance_window
    skip_final_snapshot          = true

    # enabled_cloudwatch_logs_exports = # NOT SUPPORTED

    scaling_configuration = {
      auto_pause               = true
      min_capacity             = 2
      max_capacity             = 16
      seconds_until_auto_pause = 300
      seconds_before_timeout   = 600
      timeout_action           = "ForceApplyCapacityChange"
    }

    tags = locals.env.tags
  }
}
