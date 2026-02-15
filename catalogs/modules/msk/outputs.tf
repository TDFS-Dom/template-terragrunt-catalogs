################################################################################
# MSK Cluster Outputs
################################################################################

output "cluster_arn" {
  description = "Amazon Resource Name (ARN) of the MSK cluster"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.arn } : {}
}

output "cluster_name" {
  description = "MSK cluster name"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.cluster_name } : {}
}

output "cluster_uuid" {
  description = "UUID of the MSK cluster"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.cluster_uuid } : {}
}

output "zookeeper_connect_string" {
  description = "A comma separated list of one or more hostname:port pairs to use to connect to the Apache Zookeeper cluster"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.zookeeper_connect_string } : {}
}

output "zookeeper_connect_string_tls" {
  description = "A comma separated list of one or more hostname:port pairs to use to connect to the Apache Zookeeper cluster via TLS"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.zookeeper_connect_string_tls } : {}
}

output "bootstrap_brokers" {
  description = "Plaintext connection host:port pairs"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers } : {}
}

output "bootstrap_brokers_tls" {
  description = "TLS connection host:port pairs"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_tls } : {}
}

output "bootstrap_brokers_sasl_scram" {
  description = "SASL/SCRAM connection host:port pairs"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_sasl_scram } : {}
}

output "bootstrap_brokers_sasl_iam" {
  description = "SASL/IAM connection host:port pairs"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_sasl_iam } : {}
}

output "bootstrap_brokers_vpc_connectivity_tls" {
  description = "TLS connection host:port pairs for VPC connectivity"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_vpc_connectivity_tls } : {}
}

output "bootstrap_brokers_vpc_connectivity_sasl_scram" {
  description = "SASL/SCRAM connection host:port pairs for VPC connectivity"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_vpc_connectivity_sasl_scram } : {}
}

output "bootstrap_brokers_vpc_connectivity_sasl_iam" {
  description = "SASL/IAM connection host:port pairs for VPC connectivity"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.bootstrap_brokers_vpc_connectivity_sasl_iam } : {}
}

output "current_version" {
  description = "Current version of the MSK cluster used for updates"
  value       = local.create_msk ? { for k, v in aws_msk_cluster.this : k => v.current_version } : {}
}

################################################################################
# Security Group Outputs
################################################################################

output "security_group_id" {
  description = "ID of the security group created for MSK clusters"
  value       = local.create_msk ? { for k, v in aws_security_group.msk : k => v.id } : {}
}

output "security_group_arn" {
  description = "ARN of the security group created for MSK clusters"
  value       = local.create_msk ? { for k, v in aws_security_group.msk : k => v.arn } : {}
}

output "security_group_name" {
  description = "Name of the security group created for MSK clusters"
  value       = local.create_msk ? { for k, v in aws_security_group.msk : k => v.name } : {}
}

################################################################################
# Configuration Outputs
################################################################################

output "configuration_arn" {
  description = "Amazon Resource Name (ARN) of the configuration"
  value       = local.create_msk ? { for k, v in aws_msk_configuration.this : k => v.arn } : {}
}

output "configuration_latest_revision" {
  description = "Latest revision of the configuration"
  value       = local.create_msk ? { for k, v in aws_msk_configuration.this : k => v.latest_revision } : {}
}

output "configuration_name" {
  description = "Name of the configuration"
  value       = local.create_msk ? { for k, v in aws_msk_configuration.this : k => v.name } : {}
}

################################################################################
# KMS Key Outputs
################################################################################

output "kms_key_id" {
  description = "The globally unique identifier for the KMS key used by MSK clusters"
  value       = local.create_msk ? { for k, v in aws_kms_key.msk : k => v.key_id } : {}
}

output "kms_key_arn" {
  description = "The Amazon Resource Name (ARN) of the KMS key used by MSK clusters"
  value       = local.create_msk ? { for k, v in aws_kms_key.msk : k => v.arn } : {}
}

output "kms_alias_arn" {
  description = "The Amazon Resource Name (ARN) of the KMS key alias"
  value       = local.create_msk ? { for k, v in aws_kms_alias.msk : k => v.arn } : {}
}

output "kms_alias_name" {
  description = "The display name of the KMS key alias"
  value       = local.create_msk ? { for k, v in aws_kms_alias.msk : k => v.name } : {}
}

################################################################################
# CloudWatch Log Group Outputs
################################################################################

output "cloudwatch_log_group_name" {
  description = "Name of the CloudWatch Log Group"
  value       = local.create_msk ? { for k, v in aws_cloudwatch_log_group.msk : k => v.name } : {}
}

output "cloudwatch_log_group_arn" {
  description = "ARN of the CloudWatch Log Group"
  value       = local.create_msk ? { for k, v in aws_cloudwatch_log_group.msk : k => v.arn } : {}
}

################################################################################
# SASL/SCRAM Secret Association Outputs
################################################################################

output "scram_secret_association_id" {
  description = "Amazon Resource Name (ARN) of the MSK cluster"
  value       = local.create_msk ? { for k, v in aws_msk_scram_secret_association.this : k => v.id } : {}
}

################################################################################
# Secrets Manager Outputs
################################################################################

output "secrets_manager_secret_arn" {
  description = "ARN of the auto-created Secrets Manager secret for SASL/SCRAM"
  value       = local.create_msk ? { for k, v in aws_secretsmanager_secret.msk_scram : k => v.arn } : {}
}

output "secrets_manager_secret_name" {
  description = "Name of the auto-created Secrets Manager secret for SASL/SCRAM"
  value       = local.create_msk ? { for k, v in aws_secretsmanager_secret.msk_scram : k => v.name } : {}
}

output "secrets_manager_secret_id" {
  description = "ID of the auto-created Secrets Manager secret for SASL/SCRAM"
  value       = local.create_msk ? { for k, v in aws_secretsmanager_secret.msk_scram : k => v.id } : {}
}

################################################################################
# Legacy Single Cluster Outputs (for backward compatibility)
################################################################################

output "cluster_arn_legacy" {
  description = "Amazon Resource Name (ARN) of the MSK cluster (legacy single cluster)"
  value       = local.create_msk && contains(keys(local.effective_clusters), "default") ? aws_msk_cluster.this["default"].arn : null
}

output "cluster_name_legacy" {
  description = "MSK cluster name (legacy single cluster)"
  value       = local.create_msk && contains(keys(local.effective_clusters), "default") ? aws_msk_cluster.this["default"].cluster_name : null
}

output "zookeeper_connect_string_legacy" {
  description = "A comma separated list of one or more hostname:port pairs to use to connect to the Apache Zookeeper cluster (legacy single cluster)"
  value       = local.create_msk && contains(keys(local.effective_clusters), "default") ? aws_msk_cluster.this["default"].zookeeper_connect_string : null
}

output "bootstrap_brokers_tls_legacy" {
  description = "TLS connection host:port pairs (legacy single cluster)"
  value       = local.create_msk && contains(keys(local.effective_clusters), "default") ? aws_msk_cluster.this["default"].bootstrap_brokers_tls : null
}

output "bootstrap_brokers_sasl_scram_legacy" {
  description = "SASL/SCRAM connection host:port pairs (legacy single cluster)"
  value       = local.create_msk && contains(keys(local.effective_clusters), "default") ? aws_msk_cluster.this["default"].bootstrap_brokers_sasl_scram : null
}

output "bootstrap_brokers_sasl_iam_legacy" {
  description = "SASL/IAM connection host:port pairs (legacy single cluster)"
  value       = local.create_msk && contains(keys(local.effective_clusters), "default") ? aws_msk_cluster.this["default"].bootstrap_brokers_sasl_iam : null
}

################################################################################
# Summary Outputs
################################################################################

output "cluster_summary" {
  description = "Summary of all MSK clusters created"
  value = local.create_msk ? {
    for k, v in aws_msk_cluster.this : k => {
      name                    = v.cluster_name
      arn                     = v.arn
      uuid                    = v.cluster_uuid
      kafka_version          = v.kafka_version
      number_of_broker_nodes = v.number_of_broker_nodes
      zookeeper_connect      = v.zookeeper_connect_string_tls
      bootstrap_brokers_tls  = v.bootstrap_brokers_tls
      current_version        = v.current_version
    }
  } : {}
}