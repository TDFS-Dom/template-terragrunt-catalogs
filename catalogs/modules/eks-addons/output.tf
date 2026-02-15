output "cluster_autoscaler_iam_role_arn" {
  description = "ARN of IAM role for Cluster autoscaler"
  value       = try(aws_iam_role.cluster_autoscaler[0].arn, "")
}

output "cluster_autoscaler_iam_role_name" {
  description = "Name of IAM role for Cluster autoscaler"
  value       = try(aws_iam_role.cluster_autoscaler[0].name, "")
}

# output "external_dns_iam_role_arn" {
#   description = "ARN of IAM role for External DNS"
#   value       = try(aws_iam_role.external_dns[0].arn, "")
# }

# output "external_dns_iam_role_name" {
#   description = "Name of IAM role for External DNS"
#   value       = try(aws_iam_role.external_dns[0].name, "")
# }

output "external_secrets_iam_role_arn" {
  description = "ARN of IAM role for External Secrets"
  value       = try(aws_iam_role.external_secrets[0].arn, "")
}

output "external_secrets_iam_role_name" {
  description = "Name of IAM role for External Secrets"
  value       = try(aws_iam_role.external_secrets[0].name, "")
}

output "aws_lb_controller_iam_role_arn" {
  description = "ARN of IAM role for AWS Load Balancer Controller"
  value       = try(aws_iam_role.aws_lb_controller[0].arn, "")
}

output "aws_lb_controller_iam_role_name" {
  description = "Name of IAM role for AWS Load Balancer Controller"
  value       = try(aws_iam_role.aws_lb_controller[0].name, "")
}

output "node_termination_handler_iam_role_arn" {
  description = "ARN of IAM role for Node Termination Handler"
  value       = try(aws_iam_role.node_termination_handler[0].arn, "")
}

output "node_termination_handler_iam_role_name" {
  description = "Name of IAM role for Node Termination Handler"
  value       = try(aws_iam_role.node_termination_handler[0].name, "")
}

# output "velero_iam_role_arn" {
#   description = "ARN of IAM role for Velero"
#   value       = try(aws_iam_role.velero[0].arn, "")
# }

# output "velero_iam_role_name" {
#   description = "Name of IAM role for Velero"
#   value       = try(aws_iam_role.velero[0].name, "")
# }

output "argocd_iam_role_arn" {
  description = "ARN of IAM role for Argocd"
  value       = try(aws_iam_role.argocd[0].arn, "")
}

output "argocd_iam_role_name" {
  description = "Name of IAM role for Argocd"
  value       = try(aws_iam_role.argocd[0].name, "")
}

# output "loki_iam_role_arn" {
#   description = "ARN of IAM role for Loki"
#   value       = try(aws_iam_role.loki[0].arn, "")
# }

# output "loki_iam_role_name" {
#   description = "Name of IAM role for Loki"
#   value       = try(aws_iam_role.loki[0].name, "")
# }

output "karpenter_iam_role_arn" {
  description = "ARN of IAM role for Karpenter"
  value       = try(aws_iam_role.karpenter_controller[0].arn, "")
}

output "karpenter_iam_role_name" {
  description = "Name of IAM role for Karpenter"
  value       = try(aws_iam_role.karpenter_controller[0].name, "")
}

output "crossplane_iam_role_arn" {
  description = "ARN of IAM role for Crossplane"
  value       = try(aws_iam_role.crossplane[0].arn, "")
}

output "crossplane_iam_role_name" {
  description = "Name of IAM role for Crossplane"
  value       = try(aws_iam_role.crossplane[0].name, "")
}
