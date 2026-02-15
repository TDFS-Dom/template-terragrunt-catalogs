variable "create_bitbucket_repo" {
  type        = bool
  description = "Determines whether to create a project repository in Bitbucket."
}

variable "bitbucket_repo_uuid" {
  type        = string
  default     = null
  description = "The UUID of the Bitbucket project repository"
}

variable "bitbucket_username" {
  type        = string
  description = "The username of the Bitbucket user"
}

variable "bitbucket_workspace" {
  type        = string
  description = "The workspace of the Bitbucket user"
}
variable "bitbucket_password" {
  type        = string
  description = "The password of the Bitbucket user"
}

variable "vpc_id" {
  description = "ID of the VPC where the cluster security group will be provisioned"
  type        = string
  default     = null
  validation {
    condition     = var.vpc_id != null ? can(regex("^vpc-.+$", var.vpc_id)) : true
    error_message = "Valid values for variable: must be a valid VPC Id. (ex: vpc-2f09a348)"
  }
}
variable "secret_name_bitbucket_repository" {
  type        = string
  default     = null
  description = "The name of the secret for bitbucket repository"
}
variable "secret_name_container_registry" {
  type        = string
  default     = null
  description = "The secret name of a registry-container using AWS Secrets Manager. (e.g. { 'username': 'dso-ro', 'password': '1234', 'registry': 'https://docker.io' } )"
}
variable "namespaces" {
  type        = map(string)
  default     = {}
  description = "Map of namespaces to create where key is the name and value is the namespace value."
}
variable "eks_cluster_id" {
  type        = string
  description = "The name/id of the EKS cluster. Will block on cluster creation until the cluster is really ready."
  default     = null
  validation {
    condition     = var.eks_cluster_id != null ? length(var.eks_cluster_id) > 0 : true
    error_message = "Valid values for variable: eks_cluster_id cannot be empty."
  }
}

variable "tolerations_default" {
  type        = list(map(string))
  default     = null
  description = "Default tolerations for deployment."
}

variable "node_selector_default" {
  type        = string
  default     = null
  description = "Node Selector labels for pod assignment"
}
variable "container_registry_default" {
  type        = string
  default     = null
  description = "Default container registry for pulling images."
}


variable "eks_cluster_endpoint" {
  type        = string
  description = "The endpoint for your EKS Kubernetes API."
  default     = null
  validation {
    condition     = var.eks_cluster_endpoint != null ? length(var.eks_cluster_endpoint) > 0 : true
    error_message = "Valid values for variable: eks_cluster_endpoint cannot be empty."
  }
}

variable "eks_cluster_certificate_authority_data" {
  type        = string
  description = "Nested attribute containing certificate-authority-data for your cluster. This is the base64 encoded certificate data required to communicate with your cluster."
  default     = null
  validation {
    condition     = var.eks_cluster_certificate_authority_data != null ? length(var.eks_cluster_certificate_authority_data) > 0 : true
    error_message = "Valid values for variable: eks_cluster_certificate_authority_data cannot be empty."
  }
}

variable "cluster_name" {
  type        = string
  description = "The name of the cluster."
  default     = null
}

variable "eks_provider_arn" {
  type        = list(string)
  description = "Amazon Resource Name (ARN) of the EKS Identity Provider Configuration."
}

variable "assume_role_condition_test" {
  type        = string
  description = "The condition test to use for the AssumeRoleWithWebIdentity policy."
  default     = "StringEquals"
}

variable "sts_endpoints" {
  type        = list(string)
  default     = ["sts.amazonaws.com"]
  description = "The list AWS Security Token Service (AWS STS) endpoint."
}


variable "role_path" {
  type        = string
  description = "The path for the IAM role."
  default     = "/"
}

variable "role_permissions_boundary_arn" {
  type        = string
  description = "The ARN of the policy that is used to set the permissions boundary for the IAM role."
  default     = null
}

variable "force_detach_policies" {
  type        = bool
  description = "Forces detaching policies from the IAM role when it is deleted."
  default     = false
}

variable "max_session_duration" {
  type        = number
  description = "The maximum session duration for the IAM role."
  default     = 3600
}

variable "additional_tags" {
  type        = map(string)
  description = "Additional tags to be applied to the IAM role."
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


variable "project_name" {
  description = "The name of the project in which the addons will be used"
  type        = string
  default     = "addons"
  validation {
    condition     = length(var.project_name) > 0
    error_message = "Valid values for variable: project_name cannot be empty."
  }
}


variable "bitbucket_repo" {
  type = object({
    name             = optional(string, "argo-cd")
    base_url         = optional(string, "https://bitbucket.org")
    description      = optional(string, "Argocd Project")
    visibility_level = optional(string, "private")
    commit_author    = optional(string, "AC DevOps <devops-rw@aggregatoricapaci.com>")
    author_email     = optional(string, "devops-rw@aggregatoricapaci.com")
    author_name      = optional(string, "AC DevOps")
    branch           = optional(string, "main")
  })
  default     = {}
  description = <<-EOF
  Infomation for values to create a project bitbucket.
  **Argument Reference:**
  - `name`              = (Required|string) The name of the project.
  - `base_url`          = (Required|string) This is the target Bitbucket base API endpoint. Providing a value is a requirement when working with Bitbucket CE or Bitbucket Enterprise e.g.
  - `description`       = (Optional|string) A description of the project.
  - `visibility_level`  = (Optional|string) Set to public to create a public project.
  - `commit_author`     = (Optional|string) Email of the commit author.
  - `author_email`      = (Optional|string) Email of the commit author.
  - `author_name`       = (Optional|string) Name of the commit author.
  - `branch`            = (Optional|string) Name of the branch to which to commit to.
  EOF
}



# Metric Server
variable "create_metrics_server" {
  description = "Determines whether to create a file Metric Server."
  type        = bool
  default     = true
  validation {
    condition     = contains([true, false], var.create_metrics_server)
    error_message = "Valid values for variable: create_metrics_server are `true`, `false`."
  }
}

variable "metrics_server" {
  description = "List of values within the file for Metric Server."
  type = object({
    version            = optional(string, "3.11.0")
    helm_registry      = optional(string)
    container_registry = optional(string)
    node_selector      = optional(string)
    tolerations        = optional(list(map(string)))
  })
  default = {}
}


variable "create_aws_lb_controller" {
  description = "Determines whether to attach the Load Balancer Controller policy to the role"
  type        = bool
  default     = false
}

variable "aws_lb_controller_helm_config" {
  description = "List of values within the file for Load Balancer Controller."
  type = object({
    aws_lb_controller = optional(object({
      namespace_service_accounts = optional(list(string), ["infra-tools:aws-load-balancer-controller"])
      name                       = optional(string, "aws-load-balancer-controller")
      version                    = optional(string, "1.13.3")
      repository                 = optional(string, "https://aws.github.io/eks-charts")
      chart                      = optional(string, "aws/aws-load-balancer-controller")
      irsa_role_arn              = optional(string)
    }), {})
  })
  default = {
    aws_lb_controller = {
      namespace_service_accounts = ["infra-tools:aws-load-balancer-controller"]
      name                       = "aws-load-balancer-controller"
      version                    = "1.13.3"
      repository                 = "https://aws.github.io/eks-charts"
      chart                      = "aws-load-balancer-controller"
      irsa_role_arn              = null
    }
  }
}
variable "create_node_termination_handler" {
  description = "Determines whether to attach the Load Balancer Controller policy for the TargetGroupBinding only"
  type        = bool
  default     = false
}

variable "create_cluster_autoscaler" {
  description = "Determines whether to create the Cluster Autoscaler"
  type        = bool
  default     = false
}

variable "cluster_autoscaler" {
  description = "List of values within the file for Cluster Autoscaler."
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:cluster-autoscaler"])
    cluster_ids                = optional(list(string), ["*"])
    version                    = optional(string, "9.29.3")
    irsa_role_arn              = optional(string)
    helm_registry              = optional(string)
    container_registry         = optional(string)
    node_selector              = optional(string)
    tolerations                = optional(list(map(string)))
  })
  default = {}
}


variable "create_external_secrets" {
  description = "Determines whether to create the External Secrets"
  type        = bool
  default     = false
}

variable "external_secrets" {
  description = "List of values within the file for External Secrets."
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:external-secrets"])
    secrets_manager_arns       = optional(list(string), ["arn:aws:secretsmanager:*:*:secret:*"])
    ssm_parameter_arns         = optional(list(string), ["arn:aws:ssm:*:*:parameter/*"])
    custom_kms_arn             = optional(string)
    irsa_role_arn              = optional(string)
    version                    = optional(string, "0.18.0")
    helm_registry              = optional(string)
    container_registry         = optional(string)
    node_selector              = optional(string)
    tolerations                = optional(list(map(string)))
  })
  default = {}
}
variable "create_kube_prometheus_stack" {
  description = "Determines whether to create the Prometheus Stack"
  type        = bool
  default     = false
}

variable "create_argocd_image_updater" {
  description = "Determines whether to create the ArgoCD Image Updater"
  type        = bool
  default     = false
}

variable "create_karpenter_controller" {
  description = "Determines whether to create the Karpenter Controller"
  type        = bool
  default     = false
}

variable "workload_subnet_ids" {
  description = "A list of subnet IDs where the EKS cluster (ENIs) will be provisioned along with the nodes/node groups. Node groups can be deployed within a different set of subnet IDs from within the node group configuration"
  type        = list(string)
  default     = []
  validation {
    condition = (length(var.workload_subnet_ids) > 0 ? alltrue([
      for subnet in var.workload_subnet_ids : can(regex("^subnet-", subnet))
    ]) : true)
    error_message = "Valid values for variable: all value must be a valid Subnet Id. (ex: subnet-1a2b3c4f)"
  }
}

variable "karpenter_controller" {
  description = "List of values within the file for Karpenter Controller."
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:karpenter"])
    ssm_parameter_arns         = optional(list(string), ["arn:aws:ssm:*:*:parameter/aws/service/*"])
    node_iam_instance_profile  = optional(bool, true)
    irsa_role_arn              = optional(string)
    node_role_arn              = optional(string)
    security_group_id          = optional(string)
    cluster_id                 = optional(list(string))
    enable_spot_termination    = optional(bool, true)
    tag_key                    = optional(string, "karpenter.sh/discovery")
    custom_kms_arn             = optional(string)
    version                    = optional(string, "1.5.1")
    helm_registry              = optional(string)
    container_registry         = optional(string)
    node_selector              = optional(string)
    tolerations                = optional(list(map(string)))
  })
  default = {}
}

variable "create_cilium" {
  description = "Determines whether to create the Cilium"
  type        = bool
  default     = false
}
variable "cilium" {
  description = "List of values within the file for Cilium."
  type = object({
    version            = optional(string, "1.17.5")
    helm_registry      = optional(string)
    container_registry = optional(string)
    node_selector      = optional(string)
    tolerations        = optional(list(map(string)))
  })
  default = {}
}
variable "create_crossplane" {
  description = "Determines whether to create a file Crossplane."
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_crossplane)
    error_message = "Valid values for variable: create_crossplane are `true`, `false`."
  }
}

variable "crossplane" {
  description = "List of values within the file for Crossplane."
  type = object({
    namespace_service_accounts = optional(list(string), [
      "infra-tools:crossplane",
      "infra-tools:upbound-provider-aws-*"
    ])
    version            = optional(string, "1.20.0")
    helm_registry      = optional(string)
    container_registry = optional(string)
    node_selector      = optional(string)
    tolerations        = optional(list(map(string)))
  })
  default = {}
}


variable "create_gatekeeper" {
  description = "Determines whether to create the Gatekeeper"
  type        = bool
  default     = false
}

variable "create_vector" {
  description = "Determines whether to create the Vector"
  type        = bool
  default     = false
}

variable "create_ebs_csi" {
  description = "Determines whether to create the EBS CSI"
  type        = bool
  default     = false
}

variable "ebs_csi" {
  description = "List of values for EBS CSI.`"
  type = object({
    custom_kms_arn = optional(string)
  })
  default = {}
}
variable "create_efs_csi" {
  description = "Determines whether to create the EFS CSI"
  type        = bool
  default     = false
}


# Argocd
variable "create_argocd" {
  description = "Determines whether to deploy helm chart Argocd."
  type        = bool
  default     = false
}

variable "argocd" {
  description = "List of values within the IAM role for Argocd. Map should contain the `namespace_service_accounts`"
  type = object({
    namespace_service_accounts = optional(list(string), ["argo-cd:argocd-server", "argo-cd:argocd-application-controller"])
    irsa_role_arn              = optional(string)
    url                        = optional(string, "https://argocd.example.io")
  })
  default = {}
}

variable "argocd_helm_config" {
  type = object({
    argocd = object({
      name       = optional(string, "argo-cd")
      chart      = optional(string, "argo-cd")
      repository = optional(string, "https://argoproj.github.io/argo-helm")
      version    = optional(string, "5.51.0")
    })
    argocd_app = object({
      name       = optional(string, "argocd-apps")
      chart      = optional(string, "argocd-apps")
      repository = optional(string, "https://argoproj.github.io/argo-helm")
      version    = optional(string, "1.4.1")
    })
  })
  description = "Infomation of repo helm chart of Argocd"
  default = {
    argocd     = {
      name       = "argo-cd"
      chart      = "argo-cd"
      repository = "https://argoproj.github.io/argo-helm"
      version    = "8.1.1"
    }
    argocd_app = {
      name       = "argocd-apps"
      chart      = "argocd-apps"
      repository = "https://argoproj.github.io/argo-helm"
      version    = "2.0.2"
    }
  }
}

variable "argocd_helm_values" {
  type = map(string)
  default = {
    # Argocd controller
    "controller.enableStatefulSet" = "true"
    # Argocd dex
    "dex.enabled" = "false"
    ## Argocd server
    "server.ingress.enabled" = "true"
    "applicationSet.enabled" = "false"
    "notifications.enabled"  = "false"
  }
  description = "Infomation for values to install helm chart Argocd."
}

variable "create_custom_value" {
  description = "Determines whether to create custom values on Gitlab"
  type        = bool
  default     = false
  validation {
    condition     = contains([true, false], var.create_custom_value)
    error_message = "Valid values for variable: create_custom_value are `true`, `false`."
  }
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

variable "node_termination_handler" {
  description = "List of values within the file for Node Termination Handler."
  type = object({
    namespace_service_accounts = optional(list(string), ["infra-tools:aws-node-termination-handler"])
    autoscaling_group_id       = optional(list(string), [])
    irsa_role_arn              = optional(string)
    custom_kms_arn             = optional(string)
    version                    = optional(string, "0.22.0")
    helm_registry              = optional(string)
    container_registry         = optional(string)
    node_selector              = optional(string)
    tolerations                = optional(list(map(string)))
  })
  default = {}
}

variable "aws_region" {
  description = "The AWS region where the cluster is provisioned"
  type        = string
  default     = null
  validation {
    condition     = var.aws_region != null ? can(regex("^[a-zA-Z0-9-]+$", var.aws_region)) : true
    error_message = "Valid values for variable: must be a valid AWS region. (ex: us-east-1)"
  }
}
  

variable "assume_role" {
  description = "The ARN of the IAM role to assume when accessing the cluster"
  type        = string
  default     = null
}