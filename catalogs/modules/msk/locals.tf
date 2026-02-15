locals {
  create_msk = var.create_msk

  # Legacy single cluster configuration
  legacy_cluster_config = var.cluster_name != "" ? {
    default = {
      kafka_version                    = var.kafka_version
      number_of_broker_nodes          = var.number_of_broker_nodes
      instance_type                   = var.instance_type
      ebs_volume_size                 = var.ebs_volume_size
      client_subnets                  = var.client_subnets
      security_groups                 = var.security_groups
      
      encryption_config = {
        encryption_in_transit_client_broker = var.encryption_in_transit_client_broker
        encryption_in_transit_in_cluster    = var.encryption_in_transit_in_cluster
        encryption_at_rest_kms_key_id      = var.encryption_at_rest_kms_key_id
      }
      
      monitoring_config = {
        enhanced_monitoring     = var.enhanced_monitoring
        jmx_exporter_enabled   = var.jmx_exporter_enabled
        node_exporter_enabled  = var.node_exporter_enabled
      }
      
      logging_config = {
        cloudwatch_logs_enabled    = var.cloudwatch_logs_enabled
        cloudwatch_logs_log_group  = var.cloudwatch_logs_log_group
        firehose_logs_enabled      = var.firehose_logs_enabled
        firehose_delivery_stream   = var.firehose_delivery_stream
        s3_logs_enabled            = var.s3_logs_enabled
        s3_logs_bucket             = var.s3_logs_bucket
        s3_logs_prefix             = var.s3_logs_prefix
      }
      
      client_authentication = {
        sasl_scram_enabled                    = var.client_authentication_sasl_scram_enabled
        sasl_scram_secret_association_arns   = var.client_authentication_sasl_scram_secret_association_arns
        sasl_iam_enabled                     = var.client_authentication_sasl_iam_enabled
        tls_certificate_authority_arns       = var.client_authentication_tls_certificate_authority_arns
        unauthenticated_enabled              = var.client_authentication_unauthenticated_enabled
      }
      
      configuration = var.configuration_name != null ? {
        name               = var.configuration_name
        description        = var.configuration_description
        server_properties  = var.configuration_server_properties
      } : null
      
      storage_mode = var.storage_mode
      tags         = var.cluster_tags
    }
  } : {}

  # Merge legacy and new configurations
  all_clusters = merge(local.legacy_cluster_config, var.msk_clusters)

  # Effective clusters configuration with proper defaults
  effective_clusters = {
    for k, v in local.all_clusters : k => {
      kafka_version                    = v.kafka_version
      number_of_broker_nodes          = v.number_of_broker_nodes
      instance_type                   = v.instance_type
      ebs_volume_size                 = v.ebs_volume_size
      client_subnets                  = length(v.client_subnets) > 0 ? v.client_subnets : slice(var.client_subnets, 0, min(v.number_of_broker_nodes, length(var.client_subnets)))
      security_groups                 = v.security_groups
      
      encryption_config = {
        encryption_in_transit_client_broker = try(v.encryption_config.encryption_in_transit_client_broker, "TLS")
        encryption_in_transit_in_cluster    = try(v.encryption_config.encryption_in_transit_in_cluster, true)
        encryption_at_rest_kms_key_id      = try(v.encryption_config.encryption_at_rest_kms_key_id, null)
      }
      
      monitoring_config = {
        enhanced_monitoring     = try(v.monitoring_config.enhanced_monitoring, "DEFAULT")
        jmx_exporter_enabled   = try(v.monitoring_config.jmx_exporter_enabled, false)
        node_exporter_enabled  = try(v.monitoring_config.node_exporter_enabled, false)
      }
      
      logging_config = {
        cloudwatch_logs_enabled    = try(v.logging_config.cloudwatch_logs_enabled, false)
        cloudwatch_logs_log_group  = try(v.logging_config.cloudwatch_logs_log_group, null)
        firehose_logs_enabled      = try(v.logging_config.firehose_logs_enabled, false)
        firehose_delivery_stream   = try(v.logging_config.firehose_delivery_stream, null)
        s3_logs_enabled            = try(v.logging_config.s3_logs_enabled, false)
        s3_logs_bucket             = try(v.logging_config.s3_logs_bucket, null)
        s3_logs_prefix             = try(v.logging_config.s3_logs_prefix, "")
      }
      
      client_authentication = {
        sasl_scram_enabled                    = try(v.client_authentication.sasl_scram_enabled, false)
        sasl_scram_secret_association_arns   = try(v.client_authentication.sasl_scram_secret_association_arns, [])
        sasl_iam_enabled                     = try(v.client_authentication.sasl_iam_enabled, false)
        tls_certificate_authority_arns       = try(v.client_authentication.tls_certificate_authority_arns, [])
        unauthenticated_enabled              = try(v.client_authentication.unauthenticated_enabled, false)
      }
      
      configuration = v.configuration
      storage_mode   = v.storage_mode
      tags           = v.tags
    }
  }

  # Generate cluster names with proper naming convention
  cluster_names = {
    for k, v in local.effective_clusters : k => var.no_prefix_postfix_cluster_name ? (
      k == "default" ? var.cluster_name : k
    ) : (
      var.master_prefix != "" ? (
        # Check if key already starts with master_prefix to avoid duplication
        startswith(k, var.master_prefix) ? k : "${var.master_prefix}-${k == "default" ? var.cluster_name : k}"
      ) : (k == "default" ? var.cluster_name : k)
    )
  }

  # Generate configuration names for clusters that need custom configurations
  configuration_names = {
    for k, v in local.effective_clusters : k => v.configuration != null ? (
      try(v.configuration.name, null) != null ? v.configuration.name : "${local.cluster_names[k]}-config"
    ) : null
    if v.configuration != null && try(v.configuration.server_properties, null) != null && length(keys(try(v.configuration.server_properties, {}))) > 0
  }

  # Convert server properties map to server.properties format
  server_properties_content = {
    for k, v in local.effective_clusters : k => v.configuration != null && try(v.configuration.server_properties, null) != null && length(keys(try(v.configuration.server_properties, {}))) > 0 ? join("\n", [
      for key, value in try(v.configuration.server_properties, {}) : "${key}=${value}"
    ]) : null
    if v.configuration != null
  }

  # Determine which clusters need logging configuration
  clusters_with_logging = {
    for k, v in local.effective_clusters : k => v
    if v.logging_config.cloudwatch_logs_enabled || v.logging_config.firehose_logs_enabled || v.logging_config.s3_logs_enabled
  }

  # Security group creation logic
  clusters_needing_security_group = {
    for k, v in local.effective_clusters : k => v
    if length(v.security_groups) == 0
  }

  # Common tags to be applied to all resources
  common_tags = merge(
    var.tags,
    {
      ManagedBy = "terraform"
      Module    = "msk"
    }
  )
}