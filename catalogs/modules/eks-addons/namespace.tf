resource "kubernetes_namespace" "namespaces" {
  for_each = length(local.namespaces) > 0 && var.create_argocd ? local.namespaces : {}
  metadata {
    name = each.value
  }

  lifecycle {
    ignore_changes = [
      metadata[0].annotations["downscaler/uptime"],
      metadata[0].annotations["downscaler/downtime"],
      metadata[0].annotations["downscaler/force-downtime"],
      metadata[0].annotations["downscaler/force-uptime"],
      metadata[0].annotations["downscaler/exclude"],
      metadata[0].annotations["downscaler/downtime-replicas"],
    ]
  }
}

resource "kubernetes_secret" "namespaces" {
  for_each = length(local.namespace_default) > 0 && length(local.container_registry_secret) > 0 && var.create_argocd ? local.namespace_default : {}
  metadata {
    name      = "registry-creds"
    namespace = each.value
  }
  data = {
    ".dockerconfigjson" = jsonencode({
      auths = {
        format("%s", local.container_registry_secret.registry) = {
          auth = format("%s:%s", local.container_registry_secret.username, local.container_registry_secret.password)
        }
      }
    })
  }
  type = "kubernetes.io/dockerconfigjson"
  depends_on = [
    kubernetes_namespace.namespaces,
  ]
}
