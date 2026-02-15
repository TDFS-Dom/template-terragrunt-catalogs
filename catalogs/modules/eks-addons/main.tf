resource "aws_ec2_tag" "karpenter_controller" {
  for_each = var.create_karpenter_controller && var.eks_cluster_id != null ? toset(var.workload_subnet_ids) : toset([])

  resource_id = each.value
  key         = var.karpenter_controller.tag_key
  value       = true
}