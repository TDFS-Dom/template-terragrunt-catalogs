locals {
  cluster_name              = var.cluster_name
  create_custom_value       = var.create_custom_value && var.eks_cluster_id != null ? true : false
  bitbucket_repo_uuid       = try(bitbucket_repository.repository[0].uuid, var.bitbucket_repo_uuid)
  account_id                = data.aws_caller_identity.current.account_id
  partition                 = data.aws_partition.current.partition
  dns_suffix                = data.aws_partition.current.dns_suffix
  argocd_values             = var.argocd_helm_values
  argocd_helm               = var.argocd_helm_config.argocd
  argocd_app_helm           = var.argocd_helm_config.argocd_app
  aws_lb_controller_helm    = var.aws_lb_controller_helm_config.aws_lb_controller
  namespace_default         = {
    "argocd" = "infra-tools"
  }
  namespaces              = merge(local.namespace_default, var.namespaces)
  template_bootstrap_apps         = ["templates/_helpers.tpl", "templates/application.yaml", "Chart.yaml", "README.md"]
  bitbucket_repository_secret     = try(jsondecode(data.aws_secretsmanager_secret_version.bitbucket_repo_key[0].secret_string), {})
  container_registry_secret       = try(jsondecode(data.aws_secretsmanager_secret_version.container_registry[0].secret_string), {})
}