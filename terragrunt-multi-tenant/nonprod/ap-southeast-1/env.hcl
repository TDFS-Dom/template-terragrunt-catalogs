# Set common variables for the environment. This is automatically pulled in in the root terragrunt.hcl configuration to
# feed forward to the child modules.
locals {
  master_prefix = "nonprod"
  project       = "ac"
  tags = {
    "Environment" = "Non-Production"
    "ManagedBy"   = "DevOps"
    "Owner"       = "swohn-devops"
    "Terraform"   = "True"
    "Project"     = "swohn"
  }
}
