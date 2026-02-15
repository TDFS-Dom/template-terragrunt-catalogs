# Set account-wide variables. These are automatically pulled in to configure the remote state bucket in the root
# terragrunt.hcl configuration.
locals {
  account_name   = "swohn-dev"
  aws_account_id = "123456789"
  assume_role    = "arn:aws:iam::123456789:role/terraform-execution-role"
}
