variable "eks_provider_arn" {
  type        = list(string)
  description = "Amazon Resource Name (ARN) of the EKS Identity Provider Configuration."
  validation {
    condition     = length(var.eks_provider_arn) > 0
    error_message = "Valid values for variable: provider_arn cannot be empty."
  }
}

variable "role_path" {
  description = "Path of IAM role"
  type        = string
  default     = "/"
}

variable "role_permissions_boundary_arn" {
  description = "Permissions boundary ARN to use for IAM role"
  type        = string
  default     = null
}

variable "force_detach_policies" {
  description = "Whether policies should be detached from this role when destroying"
  type        = bool
  default     = true
}

variable "max_session_duration" {
  description = "Maximum CLI/API session duration in seconds between 3600 and 43200"
  type        = number
  default     = null
}

variable "assume_role_condition_test" {
  description = "Name of the [IAM condition operator](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_elements_condition_operators.html) to evaluate when assuming the role"
  type        = string
  default     = "StringEquals"
}

variable "sts_endpoints" {
  type        = list(string)
  default     = ["sts.amazonaws.com"]
  description = "The list AWS Security Token Service (AWS STS) endpoint."
}

################################################################################
# Policies
################################################################################

# Cert Manager
variable "create_cert_manager" {
  description = "Determines whether to create the IAM role for Cert Manager"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_cert_manager)
    error_message = "Valid values for variable: create_cert_manager are `true`, `false`."
  }
}

variable "cert_manager" {
  description = "List of values within the IAM role for Cert Manager. Map should contain the `namespace_service_accounts`, `hosted_zone_arns`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:cert-manager"])
    hosted_zone_arns           = optional(list(string), ["arn:aws:route53:::hostedzone/*"])
  })
  default = {}
}

# Cluster autoscaler
variable "create_cluster_autoscaler" {
  description = "Determines whether to attach the Cluster Autoscaler IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_cluster_autoscaler)
    error_message = "Valid values for variable: create_cluster_autoscaler are `true`, `false`."
  }
}

variable "cluster_autoscaler" {
  description = "List of values within the IAM role for Cluster Autoscaler. Map should contain the `namespace_service_accounts`, `cluster_ids`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:cluster-autoscaler"])
    cluster_ids                = optional(list(string), [])
  })
  default = {}
}

# EBS CSI
variable "create_ebs_csi" {
  description = "Determines whether to attach the EBS CSI IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_ebs_csi)
    error_message = "Valid values for variable: create_ebs_csi are `true`, `false`."
  }
}

variable "ebs_csi" {
  description = "List of values within the IAM role for EBS CSI. Map should contain the `namespace_service_accounts`, `custom_kms_arn`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:ebs-csi-controller-sa"])
    custom_kms_arn             = optional(list(string), [])
  })
  default = {}
}

# EFS CSI
variable "create_efs_csi" {
  description = "Determines whether to attach the EFS CSI IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_efs_csi)
    error_message = "Valid values for variable: create_efs_csi are `true`, `false`."
  }
}

variable "efs_csi" {
  description = "List of values within the IAM role for EFS CSI. Map should contain the `namespace_service_accounts`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:efs-csi-controller-sa"])
  })
  default = {}
}

# External DNS
variable "create_external_dns" {
  description = "Determines whether to attach the External DNS IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_external_dns)
    error_message = "Valid values for variable: create_external_dns are `true`, `false`."
  }
}

variable "external_dns" {
  description = "List of values within the IAM role for External DNS. Map should contain the `namespace_service_accounts`, `hosted_zone_arns`, `assume_role_arns`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:external-dns"])
    hosted_zone_arns           = optional(list(string), ["arn:aws:route53:::hostedzone/*"])
    assume_role_arns           = optional(list(string), [])
  })
  default = {}
}

# External Secrets
variable "create_external_secrets" {
  description = "Determines whether to attach the External Secrets policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_external_secrets)
    error_message = "Valid values for variable: create_external_secrets are `true`, `false`."
  }
}

variable "external_secrets" {
  description = "List of values within the IAM role for External Secrets. Map should contain the `namespace_service_accounts`, `secrets_manager_arns`, `ssm_parameter_arns`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:external-secrets"])
    secrets_manager_arns       = optional(list(string), ["arn:aws:secretsmanager:*:*:secret:*"])
    ssm_parameter_arns         = optional(list(string), ["arn:aws:ssm:*:*:parameter/*"])
    custom_kms_arn             = optional(string)
  })
  default = {}
}

# FSx Lustre CSI
variable "create_fsx_lustre_csi" {
  description = "Determines whether to attach the FSx for Lustre CSI Driver IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_fsx_lustre_csi)
    error_message = "Valid values for variable: create_fsx_lustre_csi are `true`, `false`."
  }
}

variable "fsx_lustre_csi" {
  description = "List of values within the IAM role for Lustre CSI Driver. Map should contain the `namespace_service_accounts`, `service_role_arns`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:fsx-csi-node-sa"])
    service_role_arns          = optional(list(string), ["arn:aws:iam::*:role/aws-service-role/s3.data-source.lustre.fsx.amazonaws.com/*"])
  })
  default = {}
}

# Karpenter controller
variable "create_karpenter_controller" {
  description = "Determines whether to attach the Karpenter Controller policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_karpenter_controller)
    error_message = "Valid values for variable: create_karpenter_controller are `true`, `false`."
  }
}

variable "karpenter_controller" {
  description = "List of values within the IAM role for Karpenter Controller. Map should contain the `namespace_service_accounts`, `ssm_parameter_arns`, `enable_spot_termination`, `tag_key`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:karpenter"])
    ssm_parameter_arns         = optional(list(string), ["arn:aws:ssm:*:*:parameter/aws/service/*"])
    enable_spot_termination    = optional(bool, true)
    sqs_queue_arn              = optional(string)
    cluster_id                 = optional(list(string), ["*"])
    tag_key                    = optional(string, "karpenter.sh/discovery")
    custom_kms_arn             = optional(string)
  })
  default = {}
}

# AWS Load Balancer Controller
variable "create_aws_lb_controller" {
  description = "Determines whether to attach the Load Balancer Controller policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_aws_lb_controller)
    error_message = "Valid values for variable: create_aws_lb_controller are `true`, `false`."
  }
}

variable "aws_lb_controller" {
  description = "List of values within the IAM role for Load Balancer Controller. Map should contain the `namespace_service_accounts`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:aws-load-balancer-controller"])
  })
  default = {}
}

# https://kubernetes-sigs.github.io/aws-load-balancer-controller/v2.4/guide/targetgroupbinding/targetgroupbinding/#reference
# https://kubernetes-sigs.github.io/aws-load-balancer-controller/v2.4/deploy/installation/#setup-iam-manually
variable "create_aws_lb_targetgroup_only" {
  description = "Determines whether to attach the Load Balancer Controller policy for the TargetGroupBinding only"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_aws_lb_targetgroup_only)
    error_message = "Valid values for variable: create_aws_lb_targetgroup_only are `true`, `false`."
  }
}

variable "aws_lb_targetgroup_only" {
  description = "List of values within the IAM role for  Load Balancer Controller. Map should contain the `namespace_service_accounts`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:aws-load-balancer-controller"])
  })
  default = {}
}

# AWS Appmesh Controller
variable "create_appmesh_controller" {
  description = "Determines whether to attach the Appmesh Controller policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_appmesh_controller)
    error_message = "Valid values for variable: create_appmesh_controller are `true`, `false`."
  }
}

variable "appmesh_controller" {
  description = "List of values within the IAM role for Appmesh Controller. Map should contain the `namespace_service_accounts`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:appmesh-controller"])
  })
  default = {}
}

# AWS Appmesh envoy proxy
variable "create_appmesh_envoy_proxy" {
  description = "Determines whether to attach the Appmesh envoy proxy policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_appmesh_envoy_proxy)
    error_message = "Valid values for variable: create_appmesh_envoy_proxy are `true`, `false`."
  }
}

variable "appmesh_envoy_proxy" {
  description = "List of values within the IAM role for Appmesh envoy proxy. Map should contain the `namespace_service_accounts`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:appmesh-controller"])
  })
  default = {}
}

# Amazon Managed Service for Prometheus
variable "create_aws_prometheus" {
  description = "Determines whether to attach the Amazon Managed Service for Prometheus IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_aws_prometheus)
    error_message = "Valid values for variable: create_aws_prometheus are `true`, `false`."
  }
}

variable "aws_prometheus" {
  description = "List of values within the IAM role for Amazon Managed Service for Prometheus. Map should contain the `namespace_service_accounts`, `workspace_arns`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:managed-service-prometheus"])
    workspace_arns             = optional(list(string), ["*"])
  })
  default = {}
}

# Velero
variable "create_velero" {
  description = "Determines whether to attach the Velero IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_velero)
    error_message = "Valid values for variable: create_velero are `true`, `false`."
  }
}

variable "velero" {
  description = "List of values within the IAM role for velero. Map should contain the `namespace_service_accounts`, `s3_bucket_arns`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:velero"])
    s3_bucket_arns             = optional(list(string), ["*"])
    custom_kms_arn             = optional(string)
  })
  default = {}
}

# VPC CNI
variable "create_vpc_cni" {
  description = "Determines whether to attach the VPC CNI IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_vpc_cni)
    error_message = "Valid values for variable: create_vpc_cni are `true`, `false`."
  }
}

variable "vpc_cni" {
  description = "List of values within the IAM role for VPC CNI. Map should contain the `namespace_service_accounts`, `enable_ipv4`, `enable_ipv6`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:aws-node"])
    enable_ipv4                = optional(bool, false)
    enable_ipv6                = optional(bool, false)
  })
  default = {}
}

# Node termination handler
variable "create_node_termination_handler" {
  description = "Determines whether to attach the Node Termination Handler policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_node_termination_handler)
    error_message = "Valid values for variable: create_node_termination_handler are `true`, `false`."
  }
}

variable "node_termination_handler" {
  description = "List of values within the IAM role for Node Termination Handler. Map should contain the `namespace_service_accounts`, `sqs_queue_arns`, `autoscaling_group_id`, `custom_kms_arn`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:aws-node-termination-handler"])
    autoscaling_group_id       = optional(list(string), [])
    custom_kms_arn             = optional(string)
  })
  default = {}
}

# Argocd
variable "create_argocd" {
  description = "Determines whether to create the IAM role for Argocd"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_argocd)
    error_message = "Valid values for variable: create_argocd are `true`, `false`."
  }
}

variable "argocd" {
  description = "List of values within the IAM role for Argocd. Map should contain the `namespace_service_accounts`"
  type = object({
    namespace_service_accounts = optional(list(string), ["argocd:argocd-server"])
  })
  default = {}
}

# Loki
variable "create_loki" {
  description = "Determines whether to attach the Loki IAM policy to the role"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_loki)
    error_message = "Valid values for variable: create_loki are `true`, `false`."
  }
}

variable "loki" {
  description = "List of values within the IAM role for loki. Map should contain the `namespace_service_accounts`, `s3_bucket_arns`"
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:loki"])
    s3_bucket_arns             = optional(list(string), ["*"])
  })
  default = {}
}


variable "custom_kms_arn" {
  description = "AWS Key Management Service (AWS KMS) customer master key (CMK) to be used for encrypting the build project's."
  type        = string
  default     = null
  validation {
    condition     = var.custom_kms_arn != null ? can(regex("^arn:aws:kms:([a-zA-Z0-9\\-])+:[[:digit:]]{12}:key/.+", var.custom_kms_arn)) : true
    error_message = "Valid values for variable: must be a valid AWS KMS ARN. (ex: arn:aws:kms:us-east-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab)"
  }
}

################################################################################
# Common Variables
################################################################################

variable "tags" {
  description = "A map of tags to add to all resources."
  type        = map(string)
  default     = {}
}

variable "master_prefix" {
  description = "To specify a key prefix for aws resource"
  type        = string
  default     = "non-prod"
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.master_prefix))
    error_message = "Valid values for variable: master_prefix cannot be empty."
  }
}

variable "aws_region" {
  description = "AWS Region name to deploy resources."
  type        = string
  default     = "ap-southeast-1"
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.aws_region))
    error_message = "Valid values for variable: must be valid AWS Region names. (ex: ap-southeast-1)"
  }
}

variable "assume_role" {
  description = "AssumeRole to manage the resources within account that owns"
  type        = string
  default     = null
  validation {
    condition     = var.assume_role != null ? can(regex("^arn:aws:iam::[[:digit:]]{12}:role/.+", var.assume_role)) : true
    error_message = "Valid values for variable: must be a valid AWS IAM role ARN. (ex: arn:aws:iam::111122223333:role/AWSAFTExecution)"
  }
}
