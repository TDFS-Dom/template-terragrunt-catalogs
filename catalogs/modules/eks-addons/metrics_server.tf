resource "bitbucket_commit_file" "metrics_server" {
  count     = var.create_metrics_server && var.create_bitbucket_repo ? 1 : 0
  repo_slug = lower(var.bitbucket_repo.name)
  workspace = "swohn"
  filename  = "default-charts/metrics-server/values.yaml"
  branch    = var.bitbucket_repo.branch
  content = templatefile("${path.module}/templates/default-charts/metrics-server.yaml", {
    container_registry = coalesce(var.metrics_server.container_registry, var.container_registry_default, "null")
    tolerations        = replace(yamlencode(coalesce(var.tolerations_default, var.metrics_server.tolerations, [])), "/((?:^|\n)[\\s-]*)\"([\\w-]+)\":/", "$1$2:")
    node_selector      = coalesce(var.node_selector_default, var.metrics_server.node_selector, "{}")
  })
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of metrics-server"
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "metrics_server_chart" {
  count     = var.create_metrics_server && var.create_bitbucket_repo ? 1 : 0
  repo_slug = lower(var.bitbucket_repo.name)
  workspace = "swohn"
  filename  = "default-charts/metrics-server/Chart.yaml"
  branch    = var.bitbucket_repo.branch
  content = templatefile("${path.module}/templates/default-charts/chart.yaml", {
    name          = "metrics-server"
    version       = var.metrics_server.version
    helm_registry = "https://kubernetes-sigs.github.io/metrics-server/"
  })
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file chart of metrics-server"
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "metrics_server_custom" {
  count     = var.create_metrics_server ? 1 : 0
  repo_slug = lower(var.bitbucket_repo.name)
  workspace = "swohn"
  filename  = "default-charts/metrics-server/${local.cluster_name}.yaml"
  branch    = var.bitbucket_repo.branch
  content = templatefile("${path.module}/templates/custom-values/default.yaml", {
    cluster_id = local.cluster_name
  })
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file values of metrics-server for cluster ${local.cluster_name}"
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}
