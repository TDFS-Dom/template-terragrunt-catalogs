# IAM Policy
resource "aws_iam_policy" "replication_policy" {
  count = local.enable_replication && var.create_replication_role ? 1 : 0

  name   = format("%s-replication-policy", local.replication_role_name)
  policy = data.aws_iam_policy_document.bucket_repliation_policy[0].json
}

# IAM role 
resource "aws_iam_role" "replication_role" {
  count = local.enable_replication && var.create_replication_role ? 1 : 0

  name                 = local.replication_role_name
  description          = var.replication_role_description
  path                 = var.replication_role_path
  max_session_duration = var.replication_role_max_session_duration

  force_detach_policies = var.replication_role_force_detach_policies
  permissions_boundary  = var.replication_role_permissions_boundary_arn

  assume_role_policy = data.aws_iam_policy_document.assume_role[0].json

  tags = var.replication_role_additional_tags
}

resource "aws_iam_role_policy_attachment" "replication_role_policy" {
  count      = local.enable_replication && var.create_replication_role ? 1 : 0
  role       = aws_iam_role.replication_role[0].name
  policy_arn = aws_iam_policy.replication_policy[0].arn
}

resource "aws_iam_role_policy_attachment" "replication_role_custom_policy" {
  count      = local.enable_replication && var.create_replication_role && var.replication_custom_policy_arn != null && var.replication_custom_policy_arn != "" ? 1 : 0
  role       = aws_iam_role.replication_role[0].name
  policy_arn = var.replication_custom_policy_arn
}
