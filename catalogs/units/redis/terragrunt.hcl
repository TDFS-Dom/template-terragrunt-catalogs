include "root" {
  path = find_in_parent_folders("root.hcl")
}
# ---------------------------------------------------------------------------------------------------------------------
# Locals are named constants that are reusable within the configuration.
# ---------------------------------------------------------------------------------------------------------------------
terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/elasticache"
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
    key_arn = "12345678-1234-1234-1234-123456789012"
  }
}
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    database_subnet_group_name = "example"
    private_subnets = ["abc"]
    vpc_id = "vpc-12345678"
  }
}
dependency "eks" {
  config_path = values.eks_config_path
  mock_outputs = {
    node_security_group_id = "sg-0123456789abcdef0"
  }
}

dependency "rds-sg" {
  config_path = values.rds_sg_config_path
  mock_outputs = {
    security_group_id = "sg-0123456789abcdef0"
  }
}

inputs = {
  cluster_id               = values.name
  create_cluster           = true
  create_replication_group = false

  num_node_groups            = 1
  replicas_per_node_group    = 1
  automatic_failover_enabled = false
  multi_az_enabled           = false

  engine_version = "7.1"
  node_type      = "cache.t4g.small"

  maintenance_window = "sun:05:00-sun:09:00"
  apply_immediately  = true

  # Security Group
  vpc_id = dependency.vpc.outputs.vpc_id
  security_group_id = [
    dependency.rds-sg.outputs.security_group_id, 
    dependency.eks.outputs.node_security_group_id,
  ]
  security_group_rules = {
    egress_all = {
      description = "Node all egress"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      type        = "egress"
      cidr_ipv4   = "0.0.0.0/0"
    }
    ingress_vpc = {
      # Default type is `ingress`
      # Default port is based on the default engine port
      description = "VPC traffic"
      referenced_security_group_id   = dependency.eks.outputs.node_security_group_id
    }

  }

  # Subnet Group
  subnet_group_name        = dependency.vpc.outputs.database_subnet_group_name
  subnet_ids               = dependency.vpc.outputs.private_subnets

  # Parameter Group
  create_parameter_group      = true
  parameter_group_name        = values.name
  parameter_group_family      = "redis7"
  parameters = [
    {
      name  = "latency-tracking"
      value = "yes"
    }
  ]

}