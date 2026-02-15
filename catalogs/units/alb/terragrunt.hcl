include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/alb"
}
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    private_subnets = ["abc"]
    vpc_id          = "abc"
    public_subnets  = ["abc"]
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

# Common inputs for all environments
inputs = {
  name    = values.name
  vpc_id  = dependency.vpc.outputs.vpc_id
  subnets = dependency.vpc.outputs.private_subnets
  security_group_ingress_rules = {
    all_http = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      description = "HTTP web traffic"
      cidr_ipv4   = "10.0.0.0/8"
    }
    all_https = {
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      description = "HTTPS web traffic"
      cidr_ipv4   = "10.0.0.0/8"
    }
  }
  listeners = {
    # ----- HTTPS listener (443) -----
    "https-443" = {
      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"   # optional but recommended
      certificate_arn = values.acm_certificate                # your ACM cert

      # -- default action (no wrapper!) --
      type = "fixed_response"
      fixed_response = {
        content_type = "text/plain"
        status_code  = "404"
        message_body = "Not Found"
      }
    }

    # ----- HTTP listener (80) – permanent redirect to HTTPS -----
    "http-80" = {
      port     = 80
      protocol = "HTTP"

      # -- default action --
      type = "redirect"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }
}