include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/elb"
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

dependency "eks-addons" {
  config_path = values.eks_addons_config_path
  mock_outputs = {
    aws_lb_controller_iam_role_arn = "arn:aws:iam::904233129339:role/xxx"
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
  elb_name           = values.elb_name
  load_balancer_type = "network"
  internal           = values.internal
  http_tcp_listeners = values.http_tcp_listeners
  target_groups = values.target_groups
  vpc_id                           = dependency.vpc.outputs.vpc_id
  subnets                          = dependency.vpc.outputs.public_subnets
  security_groups = values.security_groups
  create_dns  = true
  record_name = values.record_name
  dns_zone_id = values.dns_zone_id
  enable_cross_zone_load_balancing = false
  create_s3                        = true
  s3_bucket_name                   = values.s3_bucket_name
  access_logs = {
    bucket  = values.s3_bucket_name
    prefix  = values.access_logs_prefix
    enabled = true
  }
}
