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
  extra_arguments "low_parallel" {
    commands  = ["apply"]
    arguments = ["-parallelism=1"]
  }
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/eks-addons"
  # source = "../../../../../../catalogs/modules/eks-addons"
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

dependency "eks" {
  config_path = values.eks_config_path
  mock_outputs = {
    cluster_endpoint = "https://12345678901"
    cluster_name     = "example"
    oidc_provider_arn = "arn:aws:iam::634470980732:oidc-provider/oidc.eks.ap-southeast-1.amazonaws.com/id/12345678901"
    cluster_version = "1.33"    
    cluster_certificate_authority_data = "TUlJQy9qQ0NBZWFnQXdJQkFnSUJA"
    eks_managed_node_groups_autoscaling_group_names = ["example"]
    karpenter_node_groups = {
      karpenter = {
        instance_profile_name = "nonprod-shared-service-karpenter-eks-node-group"
      }
    }
  }
}

dependency "kms" {
  config_path = values.kms_config_path
  mock_outputs = {
    key_arn = "arn:aws:kms:ap-southeast-1:904233129339:key/12345678-1234-1234-1234-123456789012"
  }
}

dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    private_subnets = ["abc"]
    vpc_id          = "abc"
  }
} 
inputs = {
  cluster_name                           = dependency.eks.outputs.cluster_name
  eks_cluster_endpoint                   = dependency.eks.outputs.cluster_endpoint
  eks_cluster_certificate_authority_data = dependency.eks.outputs.cluster_certificate_authority_data
  eks_provider_arn                       = [dependency.eks.outputs.oidc_provider_arn]
  eks_cluster_id                         = dependency.eks.outputs.cluster_name
  create_bitbucket_repo                  = values.create_bitbucket_repo
  bitbucket_repo                         = values.bitbucket_repo
  bitbucket_workspace                    = values.bitbucket_workspace
  create_karpenter_controller            = values.create_karpenter_controller
  custom_kms_arn                         = dependency.kms.outputs.key_arn
  karpenter_controller                   = values.create_karpenter_controller ? {
    # node_iam_instance_profile = dependency.eks.outputs.karpenter_node_groups["karpenter"].instance_profile_name
    node_iam_instance_profile = true
    container_registry        = "public.ecr.aws"
    custom_kms_arn            = dependency.kms.outputs.key_arn
    tag_key                   = "karpenter.sh/${local.env.master_prefix}-${local.env.project}"
    workload_subnet_ids       = dependency.vpc.outputs.private_subnets
  } : null
  assume_role                            = values.assume_role
  aws_region                             = "ap-southeast-1"
  create_cilium                          = values.create_cilium
  create_cluster_autoscaler              = values.create_cluster_autoscaler
  create_external_secrets                = values.create_external_secrets
  create_aws_lb_controller               = values.create_aws_lb_controller
  create_metrics_server                  = values.create_metrics_server
  create_node_termination_handler        = values.create_node_termination_handler
  create_crossplane                      = values.create_crossplane
  node_termination_handler               = {
    autoscaling_group_id = dependency.eks.outputs.eks_managed_node_groups_autoscaling_group_names
    custom_kms_arn       = dependency.kms.outputs.key_arn
  }
  cluster_autoscaler = {
    cluster_ids = [dependency.eks.outputs.cluster_name]
  }
  aws_lb_controller_helm_config = values.aws_lb_controller_helm_config
  create_argocd = values.create_argocd
  argocd = values.argocd
  argocd_helm_config         = values.argocd_helm_config
  argocd_helm_values = {
    # Argocd controller
    "controller.replicas" = "1"
    # Argocd dex
    "dex.enabled" = "false"
    ## Argocd redis
    # "redis.enabled" = "true"
    "redis-ha.enabled" = "false"
    # "redis-ha.replicas.servers" = 3
    # "redis-ha.replicas.sentinels" = 3
    ## Argocd server
    "server.autoscaling.enabled"                                                              = "true"
    "server.autoscaling.minReplicas"                                                          = "1"
    "server.autoscaling.maxReplicas"                                                          = "4"
    "server.autoscaling.targetCPUUtilizationPercentage"                                       = "300"
    "server.autoscaling.targetMemoryUtilizationPercentage"                                    = "300"
    "server.ingressGrpc.enabled"                                                              = "true"
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/listen-ports"             = "[{\"HTTPS\": 443}\\,{\"HTTP\": 80}]"
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/ssl-redirect"             = "443"
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/scheme"                   = "internal"
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/target-type"              = "ip"
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/group\\.name"             = values.alb_group_name
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/load-balancer-name"       = values.alb_name
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/healthcheck-port"         = "traffic-port"
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/healthcheck-path"         = "/healthz"
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/inbound-cidrs"            = values.alb_cidr
    # "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/load-balancer-attributes" = "access_logs.s3.enabled=true\\,access_logs.s3.bucket=${dependency.s3.outputs.s3_bucket_name}\\,access_logs.s3.prefix=${values.alb_name}\\,deletion_protection.enabled=true\\,routing.http.drop_invalid_header_fields.enabled=true"
    "server.ingressGrpc.annotations.alb\\.ingress\\.kubernetes\\.io/certificate-arn"          = values.acm_certificate
    "server.ingressGrpc.annotations.kubernetes\\.io/ingress\\.class"                          = "alb"
    "server.ingressGrpc.hostname"                                                             = values.hostname
    "server.ingressGrpc.path"                                                                 = "/"
    "server.ingressGrpc.pathType"                                                             = "Prefix"
    "server.service.type"                                                                     = "ClusterIP"
    "applicationSet.enabled"                                                                  = "true"
    ## Argocd repoServer
    "repoServer.autoscaling.enabled"                           = "true"
    "repoServer.autoscaling.minReplicas"                       = "1"
    "repoServer.autoscaling.maxReplicas"                       = "4"
    "repoServer.autoscaling.targetCPUUtilizationPercentage"    = "300"
    "repoServer.autoscaling.targetMemoryUtilizationPercentage" = "300"
    ## Argocd Notifications
    "notifications.enabled"           = "true"
    "notifications.extraEnv[0].name"  = "TZ"
    "notifications.extraEnv[0].value" = "Asia/Ho_Chi_Minh"

    ## Argocd enable web-based terminal
    "configs.cm.url" = values.domain_name
    "configs.params.application.namespaces" = "*"
  }
  container_registry_default = values.container_registry_default
  tolerations_default = [
    {
      key = "CriticalAddonsOnly"
      operator = "Exists"
    }
  ]
  node_selector_default = "type: infra"
}
