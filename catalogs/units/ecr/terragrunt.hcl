include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/ecr"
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

dependency "kms" {
  config_path = values.kms_config_path
  mock_outputs = {
    key_arn = "arn:aws:kms:ap-southeast-1:634470980732:key/12345678-1234-1234-1234-123456789012"
  }
}

# Common inputs for all environments
inputs = {
  encryption_configuration = {
    encryption_type = "KMS"
    kms_key_id = dependency.kms.outputs.key_arn
  }
  scan_images_on_push = true
  image_tag_mutability = values.image_tag_mutability
  image_names = values.image_names
  enable_lifecycle_policy = true
  max_image_count = values.max_image_count
  iam_principal_read_write_access = values.read_write_access_iam
}