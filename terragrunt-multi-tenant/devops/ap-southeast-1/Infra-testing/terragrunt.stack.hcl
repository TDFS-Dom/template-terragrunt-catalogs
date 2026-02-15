# Environment: Non-Production
# Region: ap-southeast-1

# Read environment-specific variables
locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract out common variables for reuse
  account_id          = local.account_vars.locals.aws_account_id
  assume_role         = local.account_vars.locals.assume_role
  account_name        = local.account_vars.locals.account_name
  env                 = local.environment_vars.locals
  aws_region          = local.region_vars.locals.aws_region
  devops_cluster_name = "${local.env.master_prefix}-devops"
  acm_certificate     = "arn:aws:acm:ap-southeast-1:634470980732:certificate/e216a48d-af80-47c0-b16d-1062fc2ab785"
  domain_name         = "devops.cardoctor.com.vn"
  dns_zone_id         = "Z005360731YN4ZE5RM167"
}


// ################## VPC (DEV Shared) ##################
unit "vpc" {
  path   = "${local.env.master_prefix}-${local.env.project}-vpc"
  source = "../../../../catalogs/units/vpc"

  values = {
    create_vpc         = true
    name               = "${local.env.master_prefix}-${local.env.project}-vpc"
    cidr               = "10.0.0.0/16"
    azs                = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
    private_subnets    = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
    public_subnets     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
    database_subnets   = ["10.0.201.0/24", "10.0.202.0/24", "10.0.203.0/24"]
    create_database_subnet_group = false
    enable_nat_gateway = true
    single_nat_gateway = true
    tags               = local.env.tags
    private_subnet_tags = {
      "karpenter.sh/discovery" = "true"
    }
  }
}

unit "kms" {
  path   = "${local.env.master_prefix}-${local.env.project}-kms"
  source = "../../../../catalogs/units/kms"
  values = {
    account_id = local.account_id
  }
}
