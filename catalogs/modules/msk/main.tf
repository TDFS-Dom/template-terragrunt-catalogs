# Data source for current AWS region
data "aws_region" "current" {}

# Data source for current AWS caller identity
data "aws_caller_identity" "current" {}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# KMS Key for MSK encryption (if needed)
resource "aws_kms_key" "msk" {
  for_each = {
    for k, v in local.effective_clusters : k => v
    if local.create_msk && v.encryption_config.encryption_at_rest_kms_key_id == null
  }

  description             = "KMS key for MSK cluster ${local.cluster_names[each.key]} encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(
    local.common_tags,
    each.value.tags,
    {
      Name = "${local.cluster_names[each.key]}-kms-key"
    }
  )
}

resource "aws_kms_alias" "msk" {
  for_each = {
    for k, v in local.effective_clusters : k => v
    if local.create_msk && v.encryption_config.encryption_at_rest_kms_key_id == null
  }

  name          = "alias/${local.cluster_names[each.key]}-msk"
  target_key_id = aws_kms_key.msk[each.key].key_id
}

# Security Group for MSK clusters (created when no security groups are provided)
resource "aws_security_group" "msk" {
  for_each = {
    for k, v in local.clusters_needing_security_group : k => v
    if local.create_msk
  }

  name_prefix = "${local.cluster_names[each.key]}-msk-"
  description = "Security group for MSK cluster ${local.cluster_names[each.key]}"
  vpc_id      = data.aws_subnet.selected[each.key].vpc_id

  # Kafka broker communication (internal)
  ingress {
    description = "Kafka broker communication"
    from_port   = 9092
    to_port     = 9098
    protocol    = "tcp"
    self        = true
  }

  # Zookeeper communication (internal)
  ingress {
    description = "Zookeeper communication"
    from_port   = 2181
    to_port     = 2181
    protocol    = "tcp"
    self        = true
  }

  # JMX monitoring (if enabled)
  dynamic "ingress" {
    for_each = each.value.monitoring_config.jmx_exporter_enabled ? [1] : []
    content {
      description = "JMX monitoring"
      from_port   = 11001
      to_port     = 11002
      protocol    = "tcp"
      self        = true
    }
  }

  # Node exporter (if enabled)
  dynamic "ingress" {
    for_each = each.value.monitoring_config.node_exporter_enabled ? [1] : []
    content {
      description = "Node exporter"
      from_port   = 11100
      to_port     = 11100
      protocol    = "tcp"
      self        = true
    }
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    local.common_tags,
    each.value.tags,
    {
      Name = "${local.cluster_names[each.key]}-msk-sg"
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

# Data source to get subnet information for VPC ID
data "aws_subnet" "selected" {
  for_each = {
    for k, v in local.effective_clusters : k => v
    if length(v.client_subnets) > 0
  }
  id = each.value.client_subnets[0]
}

# CloudWatch Log Group for MSK logging
resource "aws_cloudwatch_log_group" "msk" {
  for_each = {
    for k, v in local.clusters_with_logging : k => v
    if local.create_msk && v.logging_config.cloudwatch_logs_enabled && v.logging_config.cloudwatch_logs_log_group == null
  }

  name              = "/aws/msk/cluster/${local.cluster_names[each.key]}"
  retention_in_days = 14

  tags = merge(
    local.common_tags,
    each.value.tags,
    {
      Name = "${local.cluster_names[each.key]}-log-group"
    }
  )
}

# MSK Configuration (if custom server properties are provided)
resource "aws_msk_configuration" "this" {
  for_each = {
    for k, v in local.configuration_names : k => v
    if local.create_msk && v != null
  }

  name              = each.value
  description       = local.effective_clusters[each.key].configuration.description
  kafka_versions    = [local.effective_clusters[each.key].kafka_version]
  server_properties = local.server_properties_content[each.key]

  lifecycle {
    create_before_destroy = true
  }
}

# MSK Cluster
resource "aws_msk_cluster" "this" {
  for_each           = local.create_msk ? local.effective_clusters : {}
  cluster_name       = local.cluster_names[each.key]
  kafka_version      = each.value.kafka_version
  number_of_broker_nodes = each.value.number_of_broker_nodes
  enhanced_monitoring    = each.value.monitoring_config.enhanced_monitoring
  storage_mode          = each.value.storage_mode

  broker_node_group_info {
    instance_type   = each.value.instance_type
    client_subnets  = each.value.client_subnets
    security_groups = length(each.value.security_groups) > 0 ? each.value.security_groups : [aws_security_group.msk[each.key].id]

    storage_info {
      ebs_storage_info {
        volume_size = each.value.ebs_volume_size
      }
    }
  }

  encryption_info {
    encryption_in_transit {
      client_broker = each.value.encryption_config.encryption_in_transit_client_broker
      in_cluster    = each.value.encryption_config.encryption_in_transit_in_cluster
    }

    encryption_at_rest_kms_key_arn = coalesce(
      each.value.encryption_config.encryption_at_rest_kms_key_id,
      try(aws_kms_key.msk[each.key].arn, null)
    )
  }

  # Client authentication configuration
  dynamic "client_authentication" {
    for_each = (
      each.value.client_authentication.sasl_scram_enabled ||
      each.value.client_authentication.sasl_iam_enabled ||
      length(each.value.client_authentication.tls_certificate_authority_arns) > 0 ||
      each.value.client_authentication.unauthenticated_enabled
    ) ? [1] : []

    content {
      dynamic "sasl" {
        for_each = (
          each.value.client_authentication.sasl_scram_enabled ||
          each.value.client_authentication.sasl_iam_enabled
        ) ? [1] : []

        content {
          scram = each.value.client_authentication.sasl_scram_enabled
          iam   = each.value.client_authentication.sasl_iam_enabled
        }
      }

      dynamic "tls" {
        for_each = length(each.value.client_authentication.tls_certificate_authority_arns) > 0 ? [1] : []
        content {
          certificate_authority_arns = each.value.client_authentication.tls_certificate_authority_arns
        }
      }

      unauthenticated = each.value.client_authentication.unauthenticated_enabled
    }
  }

  # Configuration
  dynamic "configuration_info" {
    for_each = try(local.configuration_names[each.key], null) != null ? [1] : []
    content {
      arn      = aws_msk_configuration.this[each.key].arn
      revision = aws_msk_configuration.this[each.key].latest_revision
    }
  }

  # Logging configuration
  dynamic "logging_info" {
    for_each = try(local.clusters_with_logging[each.key], null) != null ? [1] : []
    content {
      dynamic "broker_logs" {
        for_each = [1]
        content {
          dynamic "cloudwatch_logs" {
            for_each = each.value.logging_config.cloudwatch_logs_enabled ? [1] : []
            content {
              enabled   = true
              log_group = coalesce(
                each.value.logging_config.cloudwatch_logs_log_group,
                try(aws_cloudwatch_log_group.msk[each.key].name, null)
              )
            }
          }

          dynamic "firehose" {
            for_each = each.value.logging_config.firehose_logs_enabled ? [1] : []
            content {
              enabled         = true
              delivery_stream = each.value.logging_config.firehose_delivery_stream
            }
          }

          dynamic "s3" {
            for_each = each.value.logging_config.s3_logs_enabled ? [1] : []
            content {
              enabled = true
              bucket  = each.value.logging_config.s3_logs_bucket
              prefix  = each.value.logging_config.s3_logs_prefix
            }
          }
        }
      }
    }
  }

  # Open monitoring configuration
  dynamic "open_monitoring" {
    for_each = (
      each.value.monitoring_config.jmx_exporter_enabled ||
      each.value.monitoring_config.node_exporter_enabled
    ) ? [1] : []

    content {
      prometheus {
        dynamic "jmx_exporter" {
          for_each = each.value.monitoring_config.jmx_exporter_enabled ? [1] : []
          content {
            enabled_in_broker = true
          }
        }

        dynamic "node_exporter" {
          for_each = each.value.monitoring_config.node_exporter_enabled ? [1] : []
          content {
            enabled_in_broker = true
          }
        }
      }
    }
  }

  tags = merge(
    local.common_tags,
    each.value.tags,
    {
      Name = local.cluster_names[each.key]
    }
  )

  depends_on = [
    aws_msk_configuration.this,
    aws_cloudwatch_log_group.msk
  ]
}

# Random password for SASL/SCRAM authentication
resource "random_password" "msk_scram" {
  for_each = {
    for k, v in local.effective_clusters : k => v
    if local.create_msk && v.client_authentication.sasl_scram_enabled && (v.secret_name != null || var.secret_name != null)
  }

  length  = 32
  special = true
}

# AWS Secrets Manager secret for MSK SASL/SCRAM
resource "aws_secretsmanager_secret" "msk_scram" {
  for_each = {
    for k, v in local.effective_clusters : k => v
    if local.create_msk && v.client_authentication.sasl_scram_enabled && (v.secret_name != null || var.secret_name != null)
  }

  name        = "AmazonMSK_${coalesce(each.value.secret_name, var.secret_name)}"
  description = "SASL/SCRAM authentication credentials for MSK cluster ${local.cluster_names[each.key]}"

  tags = merge(
    local.common_tags,
    each.value.tags,
    {
      Name        = "AmazonMSK_${coalesce(each.value.secret_name, var.secret_name)}"
      ManagedBy   = "terraform"
      ClusterName = local.cluster_names[each.key]
    }
  )
}

# AWS Secrets Manager secret version
resource "aws_secretsmanager_secret_version" "msk_scram" {
  for_each = {
    for k, v in local.effective_clusters : k => v
    if local.create_msk && v.client_authentication.sasl_scram_enabled && (v.secret_name != null || var.secret_name != null)
  }

  secret_id = aws_secretsmanager_secret.msk_scram[each.key].id
  secret_string = jsonencode({
    username = "mskuser"
    password = random_password.msk_scram[each.key].result
  })
}

# SASL/SCRAM Secret Association (if enabled)
resource "aws_msk_scram_secret_association" "this" {
  for_each = {
    for k, v in local.effective_clusters : k => v
    if local.create_msk && v.client_authentication.sasl_scram_enabled && length(v.client_authentication.sasl_scram_secret_association_arns) > 0
  }

  cluster_arn     = aws_msk_cluster.this[each.key].arn
  secret_arn_list = each.value.client_authentication.sasl_scram_secret_association_arns

  depends_on = [aws_msk_cluster.this]
}

# SASL/SCRAM Secret Association for auto-created secrets
resource "aws_msk_scram_secret_association" "auto_created" {
  for_each = {
    for k, v in local.effective_clusters : k => v
    if local.create_msk && v.client_authentication.sasl_scram_enabled && (v.secret_name != null || var.secret_name != null) && length(v.client_authentication.sasl_scram_secret_association_arns) == 0
  }

  cluster_arn     = aws_msk_cluster.this[each.key].arn
  secret_arn_list = [aws_secretsmanager_secret.msk_scram[each.key].arn]

  depends_on = [aws_msk_cluster.this, aws_secretsmanager_secret_version.msk_scram]
}