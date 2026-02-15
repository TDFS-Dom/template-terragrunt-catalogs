resource "bitbucket_repository" "repository" {
  count         = var.create_bitbucket_repo && var.bitbucket_repo_uuid == null ? 1 : 0
  owner         = "swohn"
  project_key   = "INF"
  name          = lower(var.bitbucket_repo.name)
  is_private    = true
}



resource "bitbucket_commit_file" "values" {
  depends_on = [bitbucket_repository.repository]
  count     = var.create_bitbucket_repo && var.bitbucket_repo_uuid == null ? 1 : 0
  filename  = "bootstrap/values.yaml"
  repo_slug = lower(var.bitbucket_repo.name)
  workspace = "swohn"
  branch    = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file bootstrap/values.yaml"
  content = templatefile("${path.module}/templates/bootstrap/values.yaml", {
    project                         = "infra"
    namespace                       = "infra-tools"
    repo                            = bitbucket_repository.repository[0].clone_ssh
    branch                          = var.bitbucket_repo.branch
    cluster_name                    = local.cluster_name
    create_metrics_server           = var.create_metrics_server
    create_aws_lb_controller        = var.create_aws_lb_controller
    create_node_termination_handler = var.create_node_termination_handler
    create_cluster_autoscaler       = var.create_cluster_autoscaler
    create_external_secrets         = var.create_external_secrets
    create_kube_prometheus_stack    = var.create_kube_prometheus_stack
    create_argocd_image_updater     = var.create_argocd_image_updater
    create_karpenter_controller     = var.create_karpenter_controller
    create_cilium                   = var.create_cilium
    create_crossplane               = var.create_crossplane
    create_gatekeeper               = var.create_gatekeeper
    create_vector                   = var.create_vector
    create_ebs_csi                  = var.create_ebs_csi
    create_efs_csi                  = var.create_efs_csi
  })
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}

resource "bitbucket_commit_file" "chart" {
  depends_on = [bitbucket_repository.repository]
  for_each       = { for k, v in local.template_bootstrap_apps : k => v if var.create_bitbucket_repo}
  filename       = "bootstrap/${each.value}"
  content        = templatefile("${path.module}/templates/bootstrap/${each.value}", {})
  repo_slug      = lower(var.bitbucket_repo.name)
  workspace      = "swohn"
  branch         = var.bitbucket_repo.branch
  commit_author  = var.bitbucket_repo.commit_author
  commit_message = "Argocd: add file bootstrap/${each.value}"
  lifecycle {
    ignore_changes = [
      content,
    ]
  }
}


resource "tls_private_key" "repo_key" {       # one-time, reproducible
  algorithm = "ED25519"
}

resource "bitbucket_deploy_key" "repo_key" {
  workspace  = "swohn"
  repository = lower(var.bitbucket_repo.name)
  label      = "terraform-generated"
  key        = tls_private_key.repo_key.public_key_openssh                          # true = clone-only ; false = push
}

resource "aws_secretsmanager_secret" "bitbucket_repo_key" {
  count      = var.create_bitbucket_repo ? 1 : 0
  name        = "${lower(var.bitbucket_repo.name)}-ssh-private-key"
  description = "SSH key for Bitbucket repo ${lower(var.bitbucket_repo.name)}"
}

resource "aws_secretsmanager_secret_version" "bitbucket_repo_key" {
  count     = var.create_bitbucket_repo ? 1 : 0
  secret_id     = aws_secretsmanager_secret.bitbucket_repo_key[0].id
  secret_string = jsonencode({
    private_key = tls_private_key.repo_key.private_key_openssh
    repo_ssh    = "git@github.com:softwareOneHN/${lower(var.bitbucket_repo.name)}.git"
  })
}

