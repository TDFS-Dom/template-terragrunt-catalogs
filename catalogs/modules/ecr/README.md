# AWS ECR Module

Terraform module which creates ECR resources on AWS provided by Terraform AWS provider.

## Usage
```hcl
module "ecr" {
  source        = "git@github.com:examplae/ecr.git"
  aws_region    = "ap-southeast-1"
  assume_role   = "arn:aws:iam::111122223333:role/AWSAFTExecution"
  image_names   = [
    "aws/amazonlinux"
  ]
  encryption_configuration = {
    "encryption_type" = "KMS"
    "kms_key"         = "arn:aws:kms:us-east-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
  }
  iam_principal_read_write_access = [
    "arn:aws:iam::444455556666:root"
  ]
  service_principal_readonly_access = [
    "codebuild.amazonaws.com"
  ]
}
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 0.13.1 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.1.0, < 6.0.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.1.0, < 6.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_ecr_lifecycle_policy.name](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_lifecycle_policy) | resource |
| [aws_ecr_repository.name](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository) | resource |
| [aws_ecr_repository_policy.name](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository_policy) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.repository](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_kms_alias.ecr](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/kms_alias) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_assume_role"></a> [assume\_role](#input\_assume\_role) | AssumeRole to manage the resources within account that owns | `string` | `null` | no |
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | AWS Region name to deploy resources. | `string` | `"ap-southeast-1"` | no |
| <a name="input_create_ecr"></a> [create\_ecr](#input\_create\_ecr) | A boolean flag to enable/disable module ECR | `bool` | `true` | no |
| <a name="input_enable_lifecycle_policy"></a> [enable\_lifecycle\_policy](#input\_enable\_lifecycle\_policy) | Set to false to prevent the module from adding any lifecycle policies to any repositories | `bool` | `true` | no |
| <a name="input_encryption_configuration"></a> [encryption\_configuration](#input\_encryption\_configuration) | ECR encryption configuration | <pre>object({<br>    encryption_type = string<br>    kms_key_id      = optional(string)<br>  })</pre> | <pre>{<br>  "encryption_type": "KMS"<br>}</pre> | no |
| <a name="input_iam_principal_read_write_access"></a> [iam\_principal\_read\_write\_access](#input\_iam\_principal\_read\_write\_access) | Principal ARNs to provide with read write access to the ECR | `list(string)` | `[]` | no |
| <a name="input_iam_principal_readonly_access"></a> [iam\_principal\_readonly\_access](#input\_iam\_principal\_readonly\_access) | Principal ARNs to provide with readonly access to the ECR | `list(string)` | `[]` | no |
| <a name="input_image_names"></a> [image\_names](#input\_image\_names) | List of Docker local image names, used as repository names for AWS ECR | `list(string)` | `[]` | no |
| <a name="input_image_tag_mutability"></a> [image\_tag\_mutability](#input\_image\_tag\_mutability) | The tag mutability setting for the repository. Must be one of: `MUTABLE` or `IMMUTABLE` | `string` | `"IMMUTABLE"` | no |
| <a name="input_max_image_count"></a> [max\_image\_count](#input\_max\_image\_count) | How many Docker Image versions AWS ECR will store | `number` | `20` | no |
| <a name="input_protected_tags"></a> [protected\_tags](#input\_protected\_tags) | Name of image tags prefixes that should not be destroyed. Useful if you tag images with names like `dev`, `staging`, and `prod` | `set(string)` | `[]` | no |
| <a name="input_scan_images_on_push"></a> [scan\_images\_on\_push](#input\_scan\_images\_on\_push) | Indicates whether images are scanned after being pushed to the repository (true) or not (false) | `bool` | `true` | no |
| <a name="input_service_principal_read_write_access"></a> [service\_principal\_read\_write\_access](#input\_service\_principal\_read\_write\_access) | service Principal to provide with read write access to the ECR | `list(string)` | `[]` | no |
| <a name="input_service_principal_readonly_access"></a> [service\_principal\_readonly\_access](#input\_service\_principal\_readonly\_access) | Service Principal to provide with readonly access to the ECR | `list(string)` | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to add to all resources. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_registry_id"></a> [registry\_id](#output\_registry\_id) | ECR Registry ID |
| <a name="output_repository_arn"></a> [repository\_arn](#output\_repository\_arn) | ARN of first repository created |
| <a name="output_repository_arn_map"></a> [repository\_arn\_map](#output\_repository\_arn\_map) | Map of repository names to repository ARNs |
| <a name="output_repository_name"></a> [repository\_name](#output\_repository\_name) | Name of first repository created |
| <a name="output_repository_url"></a> [repository\_url](#output\_repository\_url) | URL of first repository created |
| <a name="output_repository_url_map"></a> [repository\_url\_map](#output\_repository\_url\_map) | Map of repository names to repository URLs |
