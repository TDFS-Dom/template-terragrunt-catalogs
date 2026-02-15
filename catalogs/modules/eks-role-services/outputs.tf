output "aws_prometheus_iam_role_arn" {
  description = "ARN of IAM role for Amazon Managed Service for Prometheus"
  value       = try(aws_iam_role.aws_prometheus[0].arn, "")
}

output "aws_prometheus_iam_role_name" {
  description = "Name of IAM role for Amazon Managed Service for Prometheus"
  value       = try(aws_iam_role.aws_prometheus[0].name, "")
}

output "appmesh_controller_iam_role_arn" {
  description = "ARN of IAM role for Appmesh Controller"
  value       = try(aws_iam_role.appmesh_controller[0].arn, "")
}

output "appmesh_controller_iam_role_name" {
  description = "Name of IAM role for Appmesh Controller"
  value       = try(aws_iam_role.appmesh_controller[0].name, "")
}

output "appmesh_envoy_proxy_iam_role_arn" {
  description = "ARN of IAM role for Appmesh envoy proxy"
  value       = try(aws_iam_role.appmesh_envoy_proxy[0].arn, "")
}

output "appmesh_envoy_proxy_iam_role_name" {
  description = "Name of IAM role for Appmesh envoy proxy"
  value       = try(aws_iam_role.appmesh_envoy_proxy[0].name, "")
}

output "cert_manager_iam_role_arn" {
  description = "ARN of IAM role for Cert Manager"
  value       = try(aws_iam_role.cert_manager[0].arn, "")
}

output "cert_manager_iam_role_name" {
  description = "Name of IAM role for Cert Manager"
  value       = try(aws_iam_role.cert_manager[0].name, "")
}

output "cluster_autoscaler_iam_role_arn" {
  description = "ARN of IAM role for Cluster autoscaler"
  value       = try(aws_iam_role.cluster_autoscaler[0].arn, "")
}

output "cluster_autoscaler_iam_role_name" {
  description = "Name of IAM role for Cluster autoscaler"
  value       = try(aws_iam_role.cluster_autoscaler[0].name, "")
}

output "ebs_csi_iam_role_arn" {
  description = "ARN of IAM role for EBS CSI"
  value       = try(aws_iam_role.ebs_csi[0].arn, "")
}

output "ebs_csi_iam_role_name" {
  description = "Name of IAM role for EBS CSI"
  value       = try(aws_iam_role.ebs_csi[0].name, "")
}

output "efs_csi_iam_role_arn" {
  description = "ARN of IAM role for EFS CSI"
  value       = try(aws_iam_role.efs_csi[0].arn, "")
}

output "efs_csi_iam_role_name" {
  description = "Name of IAM role for EFS CSI"
  value       = try(aws_iam_role.efs_csi[0].name, "")
}

output "external_dns_iam_role_arn" {
  description = "ARN of IAM role for External DNS"
  value       = try(aws_iam_role.external_dns[0].arn, "")
}

output "external_dns_iam_role_name" {
  description = "Name of IAM role for External DNS"
  value       = try(aws_iam_role.external_dns[0].name, "")
}

output "external_secrets_iam_role_arn" {
  description = "ARN of IAM role for External Secrets"
  value       = try(aws_iam_role.external_secrets[0].arn, "")
}

output "external_secrets_iam_role_name" {
  description = "Name of IAM role for External Secrets"
  value       = try(aws_iam_role.external_secrets[0].name, "")
}

output "fsx_lustre_csi_iam_role_arn" {
  description = "ARN of IAM role for FSx Lustre"
  value       = try(aws_iam_role.fsx_lustre_csi[0].arn, "")
}

output "fsx_lustre_csi_iam_role_name" {
  description = "Name of IAM role for FSx Lustre"
  value       = try(aws_iam_role.fsx_lustre_csi[0].name, "")
}

output "karpenter_controller_iam_role_arn" {
  description = "ARN of IAM role for Karpenter"
  value       = try(aws_iam_role.karpenter_controller[0].arn, "")
}

output "karpenter_controller_iam_role_name" {
  description = "Name of IAM role for Karpenter"
  value       = try(aws_iam_role.karpenter_controller[0].name, "")
}

output "aws_lb_targetgroup_only_iam_role_arn" {
  description = "ARN of IAM role for AWS Load Balancer Controller addon in TargetGroup binding only"
  value       = try(aws_iam_role.aws_lb_targetgroup_only[0].arn, "")
}

output "aws_lb_targetgroup_only_iam_role_name" {
  description = "Name of IAM role for AWS Load Balancer Controller addon in TargetGroup binding only"
  value       = try(aws_iam_role.aws_lb_targetgroup_only[0].name, "")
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

output "velero_iam_role_arn" {
  description = "ARN of IAM role for Velero"
  value       = try(aws_iam_role.velero[0].arn, "")
}

output "velero_iam_role_name" {
  description = "Name of IAM role for Velero"
  value       = try(aws_iam_role.velero[0].name, "")
}

output "vpc_cni_iam_role_arn" {
  description = "ARN of IAM role for Amazon VPC CNI Plugin"
  value       = try(aws_iam_role.vpc_cni[0].arn, "")
}

output "vpc_cni_iam_role_name" {
  description = "Name of IAM role for Amazon VPC CNI Plugin"
  value       = try(aws_iam_role.vpc_cni[0].name, "")
}

output "argocd_iam_role_arn" {
  description = "ARN of IAM role for Argocd"
  value       = try(aws_iam_role.argocd[0].arn, "")
}

output "argocd_iam_role_name" {
  description = "Name of IAM role for Argocd"
  value       = try(aws_iam_role.argocd[0].name, "")
}

output "loki_iam_role_arn" {
  description = "ARN of IAM role for Loki"
  value       = try(aws_iam_role.loki[0].arn, "")
}

output "loki_iam_role_name" {
  description = "Name of IAM role for Loki"
  value       = try(aws_iam_role.loki[0].name, "")
}

output "karpenter_iam_role_arn" {
  description = "ARN of IAM role for Karpenter"
  value       = try(aws_iam_role.karpenter_controller[0].arn, "")
}

output "karpenter_iam_role_name" {
  description = "Name of IAM role for Karpenter"
  value       = try(aws_iam_role.karpenter_controller[0].name, "")
}

