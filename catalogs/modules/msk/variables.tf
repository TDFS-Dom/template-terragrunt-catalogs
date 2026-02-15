variable "create_msk" {
  description = "Controls if MSK resources should be created"
  type        = bool
  default     = true
}

variable "master_prefix" {
  description = "Master prefix for naming convention"
  type        = string
  default     = ""
}

variable "no_prefix_postfix_cluster_name" {
  description = "Flag to disable adding prefix and postfix to cluster names"
  type        = bool
  default     = false
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "assume_role" {
  description = "IAM role to assume for MSK operations"
  type        = string
  default     = null
}

variable "tags" {
  description = "A map of tags to assign to all resources"
  type        = map(string)
  default     = {}
}

# Legacy single cluster support (backward compatibility)
variable "cluster_name" {
  description = "Name of the MSK cluster (legacy support)"
  type        = string
  default     = ""
}

variable "kafka_version" {
  description = "Specify the desired Kafka software version"
  type        = string
  default     = "3.4.0"
  validation {
    condition     = contains(["3.4.0", "3.3.2", "3.2.0", "3.1.1", "2.8.1", "2.7.1", "2.6.2"], var.kafka_version)
    error_message = "kafka_version must be one of the supported versions: 3.4.0, 3.3.2, 3.2.0, 3.1.1, 2.8.1, 2.7.1, 2.6.2."
  }
}

variable "number_of_broker_nodes" {
  description = "The desired total number of broker nodes in the kafka cluster"
  type        = number
  default     = 3
  validation {
    condition     = var.number_of_broker_nodes >= 3
    error_message = "number_of_broker_nodes must be at least 3 for Multi-AZ deployment."
  }
}

variable "instance_type" {
  description = "Specify the instance type to use for the kafka brokers"
  type        = string
  default     = "kafka.m5.large"
  validation {
    condition = contains([
      "kafka.t3.small", "kafka.m5.large", "kafka.m5.xlarge", "kafka.m5.2xlarge",
      "kafka.m5.4xlarge", "kafka.m5.8xlarge", "kafka.m5.12xlarge", "kafka.m5.16xlarge",
      "kafka.m5.24xlarge", "kafka.r5.large", "kafka.r5.xlarge", "kafka.r5.2xlarge",
      "kafka.r5.4xlarge", "kafka.r5.8xlarge", "kafka.r5.12xlarge", "kafka.r5.16xlarge",
      "kafka.r5.24xlarge"
    ], var.instance_type)
    error_message = "instance_type must be a valid MSK instance type."
  }
}

variable "ebs_volume_size" {
  description = "The size in GiB of the EBS volume for the data drive on each broker node"
  type        = number
  default     = 1000
  validation {
    condition     = var.ebs_volume_size >= 1 && var.ebs_volume_size <= 16384
    error_message = "ebs_volume_size must be between 1 and 16384 GiB."
  }
}

variable "client_subnets" {
  description = "A list of subnets to connect to in client VPC"
  type        = list(string)
  default     = []
}

variable "security_groups" {
  description = "List of security group IDs to be allowed to connect to the cluster"
  type        = list(string)
  default     = []
}

variable "encryption_in_transit_client_broker" {
  description = "Encryption setting for data in transit between clients and brokers"
  type        = string
  default     = "TLS"
  validation {
    condition     = contains(["TLS", "TLS_PLAINTEXT", "PLAINTEXT"], var.encryption_in_transit_client_broker)
    error_message = "encryption_in_transit_client_broker must be one of: TLS, TLS_PLAINTEXT, PLAINTEXT."
  }
}

variable "encryption_in_transit_in_cluster" {
  description = "Whether data communication among broker nodes is encrypted"
  type        = bool
  default     = true
}

variable "encryption_at_rest_kms_key_id" {
  description = "You may specify a KMS key short ID or ARN (it will always output an ARN) to use for encrypting your data at rest"
  type        = string
  default     = null
}

variable "enhanced_monitoring" {
  description = "Specify the desired enhanced MSK CloudWatch monitoring level"
  type        = string
  default     = "DEFAULT"
  validation {
    condition     = contains(["DEFAULT", "PER_BROKER", "PER_TOPIC_PER_BROKER", "PER_TOPIC_PER_PARTITION"], var.enhanced_monitoring)
    error_message = "enhanced_monitoring must be one of: DEFAULT, PER_BROKER, PER_TOPIC_PER_BROKER, PER_TOPIC_PER_PARTITION."
  }
}

variable "jmx_exporter_enabled" {
  description = "Indicates whether you want to enable or disable the JMX Exporter"
  type        = bool
  default     = false
}

variable "node_exporter_enabled" {
  description = "Indicates whether you want to enable or disable the Node Exporter"
  type        = bool
  default     = false
}

variable "cloudwatch_logs_enabled" {
  description = "Indicates whether you want to enable or disable streaming broker logs to Cloudwatch Logs"
  type        = bool
  default     = false
}

variable "cloudwatch_logs_log_group" {
  description = "Name of the Cloudwatch Log Group to deliver logs to"
  type        = string
  default     = null
}

variable "firehose_logs_enabled" {
  description = "Indicates whether you want to enable or disable streaming broker logs to Kinesis Data Firehose"
  type        = bool
  default     = false
}

variable "firehose_delivery_stream" {
  description = "Name of the Kinesis Data Firehose delivery stream to deliver logs to"
  type        = string
  default     = null
}

variable "s3_logs_enabled" {
  description = "Indicates whether you want to enable or disable streaming broker logs to S3"
  type        = bool
  default     = false
}

variable "s3_logs_bucket" {
  description = "Name of the S3 bucket to deliver logs to"
  type        = string
  default     = null
}

variable "s3_logs_prefix" {
  description = "Prefix to append to the folder name"
  type        = string
  default     = ""
}

variable "client_authentication_sasl_scram_enabled" {
  description = "Enables SASL/SCRAM client authentication via AWS Secrets Manager"
  type        = bool
  default     = false
}

variable "client_authentication_sasl_scram_secret_association_arns" {
  description = "List of AWS Secrets Manager secret ARNs for SASL/SCRAM authentication"
  type        = list(string)
  default     = []
}

variable "client_authentication_sasl_iam_enabled" {
  description = "Enables client authentication via IAM policies"
  type        = bool
  default     = false
}

variable "client_authentication_tls_certificate_authority_arns" {
  description = "List of ACM Certificate Authority Amazon Resource Names (ARNs)"
  type        = list(string)
  default     = []
}

variable "client_authentication_unauthenticated_enabled" {
  description = "Enables unauthenticated access"
  type        = bool
  default     = false
}

variable "configuration_name" {
  description = "Name of the configuration"
  type        = string
  default     = null
}

variable "configuration_description" {
  description = "Description of the configuration"
  type        = string
  default     = "MSK Configuration"
}

variable "configuration_server_properties" {
  description = "Contents of the server.properties file"
  type        = map(string)
  default     = {}
}

variable "jmx_exporter_jvm_options" {
  description = "JVM options for JMX Exporter"
  type        = string
  default     = "-Xms256m -Xmx512m"
}

variable "storage_mode" {
  description = "Controls storage mode for supported storage tiers"
  type        = string
  default     = null
  validation {
    condition = var.storage_mode == null || contains([
      "LOCAL", "TIERED"
    ], var.storage_mode)
    error_message = "storage_mode must be either LOCAL or TIERED."
  }
}

variable "cluster_tags" {
  description = "A map of tags to assign to the cluster (legacy support)"
  type        = map(string)
  default     = {}
}

# Secret management
variable "secret_name" {
  description = "Base name for the secret (legacy support). Will be prefixed with 'AmazonMSK_'"
  type        = string
  default     = null
}

# New multiple clusters support
variable "msk_clusters" {
  description = "Map of MSK cluster configurations"
  type = map(object({
    kafka_version                    = optional(string, "3.4.0")
    number_of_broker_nodes          = optional(number, 3)
    instance_type                   = optional(string, "kafka.m5.large")
    ebs_volume_size                 = optional(number, 1000)
    client_subnets                  = optional(list(string), [])
    security_groups                 = optional(list(string), [])
    
    encryption_config = optional(object({
      encryption_in_transit_client_broker = optional(string, "TLS")
      encryption_in_transit_in_cluster    = optional(bool, true)
      encryption_at_rest_kms_key_id      = optional(string, null)
    }), {})
    
    monitoring_config = optional(object({
      enhanced_monitoring     = optional(string, "DEFAULT")
      jmx_exporter_enabled   = optional(bool, false)
      node_exporter_enabled  = optional(bool, false)
    }), {})
    
    logging_config = optional(object({
      cloudwatch_logs_enabled    = optional(bool, false)
      cloudwatch_logs_log_group  = optional(string, null)
      firehose_logs_enabled      = optional(bool, false)
      firehose_delivery_stream   = optional(string, null)
      s3_logs_enabled            = optional(bool, false)
      s3_logs_bucket             = optional(string, null)
      s3_logs_prefix             = optional(string, "")
    }), {})
    
    client_authentication = optional(object({
      sasl_scram_enabled                    = optional(bool, false)
      sasl_scram_secret_association_arns   = optional(list(string), [])
      sasl_iam_enabled                     = optional(bool, false)
      tls_certificate_authority_arns       = optional(list(string), [])
      unauthenticated_enabled              = optional(bool, false)
    }), {})
    
    configuration = optional(object({
      name               = optional(string, null)
      description        = optional(string, "MSK Configuration")
      server_properties  = optional(map(string), {})
    }), null)
    
    # Secret management for SASL/SCRAM authentication
    secret_name = optional(string, null)  # User input for secret name (e.g., "nonprod-swohn-secret")
    
    storage_mode = optional(string, null)
    tags         = optional(map(string), {})
  }))
  default = {}
  
  
  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : v.ebs_volume_size >= 1 && v.ebs_volume_size <= 16384
    ])
    error_message = "All clusters must have EBS volume size between 1 and 16384 GiB."
  }
  
  validation {
    condition = alltrue([
      for k, v in var.msk_clusters : contains([
        "kafka.t3.small", "kafka.m5.large", "kafka.m5.xlarge", "kafka.m5.2xlarge",
        "kafka.m5.4xlarge", "kafka.m5.8xlarge", "kafka.m5.12xlarge", "kafka.m5.16xlarge",
        "kafka.m5.24xlarge", "kafka.r5.large", "kafka.r5.xlarge", "kafka.r5.2xlarge",
        "kafka.r5.4xlarge", "kafka.r5.8xlarge", "kafka.r5.12xlarge", "kafka.r5.16xlarge",
        "kafka.r5.24xlarge"
      ], v.instance_type)
    ])
    error_message = "All clusters must use valid MSK instance types."
  }
}