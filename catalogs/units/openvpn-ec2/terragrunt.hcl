include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../../../../catalogs/modules/openvpn-ec2"
}

dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    private_subnets = "subnet-1a2b3c4f"
    vpc_id          = "vpc-2f09a348"
    public_subnets  = "subnet-1a2b3c4f"
    vpc_cidr_block  = "10.0.0.0/16"
  }
}
locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract out common variables for reuse
  env          = local.environment_vars.locals
  account_id   = local.account_vars.locals.aws_account_id
  assume_role  = local.account_vars.locals.assume_role
  account_name = local.account_vars.locals.account_name
}

inputs = {
  aws_region = "ap-southeast-1"

  # shared_credentials_file = "/path/to/.aws/credentials"

  profile = "nonprod-shared-service"

  ovpn_users = ["dev", "devops"]

  vpc_id = dependency.vpc.outputs.vpc_id
  subnet_id = dependency.vpc.outputs.public_subnets[0]
  key_pair_name = "dev-ssm-tunnel"
}
