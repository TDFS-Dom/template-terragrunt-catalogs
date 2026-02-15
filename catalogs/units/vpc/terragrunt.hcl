include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  // NOTE: Take note that this source here uses
  // a Git URL instead of a local path.
  //
  // This is because units and stacks are generated
  // as shallow directories when consumed.
  //
  // Assume that a user consuming this unit will exclusively have access
  // to the directory this file is in, and nothing else in this repository.
  
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/vpc"

}

inputs = {
  name = values.name  
  cidr = values.cidr
  azs             = values.azs
  private_subnets = values.private_subnets
  public_subnets  = values.public_subnets
  database_subnets = values.database_subnets
  create_database_subnet_group = values.create_database_subnet_group
  enable_nat_gateway = values.enable_nat_gateway
  single_nat_gateway = values.single_nat_gateway
  tags = values.tags
  private_subnet_tags = values.private_subnet_tags
  enable_vpn_gateway = values.enable_vpn_gateway
  vpn_gateway_id = values.vpn_gateway_id
  propagate_private_route_tables_vgw = values.propagate_private_route_tables_vgw
}