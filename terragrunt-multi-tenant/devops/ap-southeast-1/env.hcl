# Set common variables for the environment. This is automatically pulled in in the root terragrunt.hcl configuration to
# feed forward to the child modules.
locals {
  master_prefix = "nonprod"
  project       = "shared-service"
  tags = {
    "Environment" = "Non-Prod"
    "ManagedBy"   = "DevOps"
    "Owner"       = "SWOHN-DevOps"
    "Project"     = "shared-service"
    "Terraform"   = "True"
  }
}
