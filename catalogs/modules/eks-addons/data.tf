data "aws_partition" "current" {}

data "aws_caller_identity" "current" {}

data "aws_secretsmanager_secret" "bitbucket_repo_key" {
  count = var.secret_name_bitbucket_repository != null ? 1 : 0
  name  = var.secret_name_bitbucket_repository
}

data "aws_secretsmanager_secret_version" "bitbucket_repo_key" {
  count     = var.secret_name_bitbucket_repository != null ? 1 : 0
  secret_id = data.aws_secretsmanager_secret.bitbucket_repo_key[0].id
}

data "aws_secretsmanager_secret" "container_registry" {
  count = var.secret_name_container_registry != null ? 1 : 0
  name  = var.secret_name_container_registry
}

data "aws_secretsmanager_secret_version" "container_registry" {
  count     = var.secret_name_container_registry != null ? 1 : 0
  secret_id = data.aws_secretsmanager_secret.container_registry[0].id
}