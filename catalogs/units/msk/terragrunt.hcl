include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  // NOTE: Take note that this source here uses
  // a Git URL instead of a local path.
  //
  // This is because units and stacks are generated
  // as shallow directories when consumed.
  //
  // Assume that a user consuming this unit will exclusively have access
  // to the directory this file is in, and nothing else in this repository.
  
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/msk"
}
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    private_subnets = ["abc"]
    vpc_id          = "abc"
  }
}
inputs = {
  # Global MSK configuration
  create_msk                          = try(values.create_msk, true)
  no_prefix_postfix_cluster_name     = try(values.no_prefix_postfix_cluster_name, false)
  master_prefix                      = try(values.master_prefix, "dev")
  aws_region                         = try(values.aws_region, "ap-southeast-1")
  assume_role                        = try(values.assume_role, null)
  tags                              = try(values.tags, {})
  
  # Legacy single cluster support (backward compatibility)
  cluster_name                              = try(values.cluster_name, try(values.name, ""))
  kafka_version                            = try(values.kafka_version, "3.4.0")
  number_of_broker_nodes                   = try(values.number_of_broker_nodes, 3)
  instance_type                            = try(values.instance_type, "kafka.m5.large")
  ebs_volume_size                          = try(values.ebs_volume_size, 1000)
  client_subnets                           = try(values.client_subnets, dependency.vpc.outputs.private_subnets)
  security_groups                          = try(values.security_groups, [])
  encryption_in_transit_client_broker      = try(values.encryption_in_transit_client_broker, "TLS")
  encryption_in_transit_in_cluster         = try(values.encryption_in_transit_in_cluster, true)
  encryption_at_rest_kms_key_id           = try(values.encryption_at_rest_kms_key_id, null)
  enhanced_monitoring                      = try(values.enhanced_monitoring, "DEFAULT")
  jmx_exporter_enabled                     = try(values.jmx_exporter_enabled, false)
  node_exporter_enabled                    = try(values.node_exporter_enabled, false)
  cloudwatch_logs_enabled                  = try(values.cloudwatch_logs_enabled, false)
  cloudwatch_logs_log_group               = try(values.cloudwatch_logs_log_group, null)
  firehose_logs_enabled                    = try(values.firehose_logs_enabled, false)
  firehose_delivery_stream                 = try(values.firehose_delivery_stream, null)
  s3_logs_enabled                          = try(values.s3_logs_enabled, false)
  s3_logs_bucket                           = try(values.s3_logs_bucket, null)
  s3_logs_prefix                           = try(values.s3_logs_prefix, "")
  client_authentication_sasl_scram_enabled = try(values.client_authentication_sasl_scram_enabled, false)
  client_authentication_sasl_scram_secret_association_arns = try(values.client_authentication_sasl_scram_secret_association_arns, [])
  client_authentication_sasl_iam_enabled  = try(values.client_authentication_sasl_iam_enabled, false)
  client_authentication_tls_certificate_authority_arns = try(values.client_authentication_tls_certificate_authority_arns, [])
  client_authentication_unauthenticated_enabled = try(values.client_authentication_unauthenticated_enabled, false)
  configuration_name                       = try(values.configuration_name, null)
  configuration_description                = try(values.configuration_description, "MSK Configuration")
  configuration_server_properties          = try(values.configuration_server_properties, {})
  storage_mode                             = try(values.storage_mode, "LOCAL")
  cluster_tags                             = try(values.cluster_tags, {})
  
  # New multiple clusters support
  msk_clusters = try(values.msk_clusters, {
    # Sample multi-cluster configuration for reference
    # Remove or modify based on your requirements
    # 
    # "events-cluster" = {
    #   kafka_version          = "3.4.0"
    #   number_of_broker_nodes = 3
    #   instance_type          = "kafka.m5.large"
    #   ebs_volume_size        = 1000
    #   client_subnets         = [] # Provide your subnet IDs
    #   security_groups        = [] # Optional: provide existing security group IDs
    #   
    #   encryption_config = {
    #     encryption_in_transit_client_broker = "TLS"
    #     encryption_in_transit_in_cluster    = true
    #     encryption_at_rest_kms_key_id      = null # Will create a new KMS key
    #   }
    #   
    #   monitoring_config = {
    #     enhanced_monitoring   = "DEFAULT"
    #     jmx_exporter_enabled = false
    #     node_exporter_enabled = false
    #   }
    #   
    #   logging_config = {
    #     cloudwatch_logs_enabled = false
    #     s3_logs_enabled        = false
    #   }
    #   
    #   client_authentication = {
    #     sasl_iam_enabled        = false
    #     unauthenticated_enabled = true  # Only for development
    #   }
    #   
    #   tags = {
    #     Purpose = "event-streaming"
    #   }
    # }
    # 
    # "analytics-cluster" = {
    #   kafka_version          = "3.4.0"
    #   number_of_broker_nodes = 3
    #   instance_type          = "kafka.t3.small"  # Cost-optimized for dev
    #   ebs_volume_size        = 100
    #   client_subnets         = [] # Provide your subnet IDs
    #   
    #   encryption_config = {
    #     encryption_in_transit_client_broker = "TLS_PLAINTEXT"  # More flexible for dev
    #     encryption_in_transit_in_cluster    = false
    #   }
    #   
    #   client_authentication = {
    #     unauthenticated_enabled = true  # Simplified for development
    #   }
    #   
    #   tags = {
    #     Purpose = "analytics"
    #     Environment = "development"
    #   }
    # }
  })
}