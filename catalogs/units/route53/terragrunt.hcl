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
  
  source = "../../../../../../catalogs/modules/route53"

}
dependency "nlb" {
  config_path = values.nlb_config_path
  mock_outputs = {
    arn = "arn"
  }
}
inputs = {
  zones = {
   "${values.domain}" = {
      comment = "terraform-aws-modules-example.com (production)"
   }
  }
  zone_name = "${values.domain}"
  records_jsonencoded = jsonencode([
      {
        name = "argocd.${values.domain}"
        type = "A"
        value = "${dependency.nlb.outputs.arn}"
      }
  ])
}