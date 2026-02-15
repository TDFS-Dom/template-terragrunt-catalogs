data "aws_partition" "current" {}
#data "aws_caller_identity" "current" {}

locals {
  iam_role_policy_prefix = "arn:${data.aws_partition.current.partition}:iam::aws:policy"
}
################################################################################
# Node IAM Role
# This is used by the nodes launched by Karpenter
################################################################################
data "aws_iam_policy_document" "assume_role_policy" {
  count = var.create ? 1 : 0

  statement {
    sid     = "EKSNodeAssumeRole"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.${data.aws_partition.current.dns_suffix}"]
    }
  }
}

resource "aws_iam_role" "node_role" {
  count = var.create ? 1 : 0

  name                  = substr(format("%s-%s-eks-node-group", var.cluster_name, coalesce(var.name, var.iam_role_name)), 0, 63)
  description           = var.iam_role_description
  path                  = var.iam_role_path
  assume_role_policy    = data.aws_iam_policy_document.assume_role_policy[0].json
  permissions_boundary  = var.iam_role_permissions_boundary
  force_detach_policies = true

  tags = merge(var.tags, var.iam_role_tags)
}

# Policies attached ref https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_node_group
resource "aws_iam_role_policy_attachment" "this" {
  for_each = { for k, v in toset(compact([
    "${local.iam_role_policy_prefix}/AmazonEKSWorkerNodePolicy",
    "${local.iam_role_policy_prefix}/AmazonEC2ContainerRegistryReadOnly",
    "${local.iam_role_policy_prefix}/AmazonEKS_CNI_Policy",
    "${local.iam_role_policy_prefix}/AmazonEC2ContainerRegistryPowerUser",
    "${local.iam_role_policy_prefix}/AmazonS3FullAccess",
    "${local.iam_role_policy_prefix}/AmazonCognitoPowerUser"
  ])) : k => v if var.create }

  policy_arn = each.value
  role       = aws_iam_role.node_role[0].name
}

resource "aws_iam_role_policy_attachment" "additional" {
  for_each = { for k, v in var.iam_role_additional_policies : k => v if var.create }

  policy_arn = each.value
  role       = aws_iam_role.node_role[0].name
}

resource "aws_iam_instance_profile" "instance_profile" {
  count = var.create && var.create_instance_profile ? 1 : 0

  name = substr(format("%s-%s-eks-node-group", var.cluster_name, coalesce(var.name, var.iam_role_name)), 0, 63)
  path = var.iam_role_path
  role = aws_iam_role.node_role[0].name

  tags = merge(var.tags, var.iam_role_tags)
}
