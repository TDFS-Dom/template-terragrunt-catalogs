resource "bitbucket_commit_file" "cilium" {
  count     = var.create_cilium && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace = "swohn"
  filename    = "default-charts/cilium/values.yaml"
  branch    = var.bitbucket_repo.branch
  content = templatefile("${path.module}/templates/default-charts/cilium.yaml", {
    container_registry = coalesce(var.cilium.container_registry, var.container_registry_default, "null")
    tolerations        = replace(yamlencode(coalesce(var.tolerations_default, var.cilium.tolerations, [])), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
    node_selector      = replace(yamlencode(coalesce(var.node_selector_default, var.cilium.node_selector, "{}")), "\"", "")
  })
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of cilium"
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "cilium_chart" {
  count     = var.create_cilium && var.create_bitbucket_repo ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace = "swohn"
  filename    = "default-charts/cilium/Chart.yaml"
  branch    = var.bitbucket_repo.branch
  content = templatefile("${path.module}/templates/default-charts/chart.yaml", {
    name          = "cilium"
    version       = var.cilium.version
    helm_registry = "https://helm.cilium.io/"
  })
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file chart of cilium"
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "cilium_custom" {
  count     = var.create_cilium && local.create_custom_value ? 1 : 0
  repo_slug   = var.bitbucket_repo.name
  workspace = "swohn"
  filename    = "default-charts/cilium/${local.cluster_name}.yaml"
  branch    = var.bitbucket_repo.branch
  content = templatefile("${path.module}/templates/custom-values/default.yaml", {
    cluster_id = local.cluster_name
  })
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of cilium for cluster ${local.cluster_name}"
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}
