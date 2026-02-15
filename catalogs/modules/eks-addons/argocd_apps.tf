resource "helm_release" "argocd_app" {
  count               = var.create_argocd ? 1 : 0
  name                = local.argocd_app_helm.name
  repository          = local.argocd_app_helm.repository
  repository_username = null
  repository_password = null
  chart               = local.argocd_app_helm.chart
  version             = local.argocd_app_helm.version
  namespace           = local.namespace_default.argocd
  timeout             = 600
  cleanup_on_fail     = true
  reuse_values        = true
  reset_values        = true

  values = [
    templatefile("${path.module}/templates/default-charts/argocd-apps.yaml", {
      repo      = "git@github.com:softwareOneHN/${lower(var.bitbucket_repo.name)}.git"
      namespace = local.namespace_default.argocd
      branch    = var.bitbucket_repo.branch
    })
  ]

  depends_on = [
    kubernetes_namespace.namespaces,
    helm_release.argocd
  ]
}
