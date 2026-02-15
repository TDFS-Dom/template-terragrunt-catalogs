include "root" {
  path = find_in_parent_folders("root.hcl")
}
# ---------------------------------------------------------------------------------------------------------------------
# Locals are named constants that are reusable within the configuration.
# ---------------------------------------------------------------------------------------------------------------------
terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/security-groups"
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

dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    database_subnet_group_name = "example"
    vpc_id = "vpc-12345678"
    vpc_cidr_block = "10.0.0.0/16"
  }
}

dependency "eks" {
  config_path = values.eks_config_path
  mock_outputs = {
    node_security_group_id = "sg-0123456789abcdef0"

  }
}

inputs = {
  name        = values.name
  description = "Security group for RDS with custom ports open within VPC ${dependency.vpc.outputs.database_subnet_group_name}"
  vpc_id      = dependency.vpc.outputs.vpc_id

  computed_ingress_with_source_security_group_id = [
    {
      rule                     = "mysql-tcp"
      source_security_group_id = dependency.eks.outputs.node_security_group_id
    }
  ]
}