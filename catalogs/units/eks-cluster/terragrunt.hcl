include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/modules/eks"
  # source = "../../../../../../catalogs/modules/eks"
}
dependency "vpc" {
  config_path = values.vpc_config_path
  mock_outputs = {
    private_subnets = ["abc"]
    vpc_id          = "abc"
  }
}

dependency "kms" {
  config_path = values.kms_config_path
  mock_outputs = {
    key_arn = "arn:aws:kms:ap-southeast-1:634470980732:key/12345678-1234-1234-1234-123456789012"
  }
}
locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract out common variables for reuse
  env          = local.environment_vars.locals
  cluster_name = values.cluster_name
  account_id   = local.account_vars.locals.aws_account_id
  assume_role  = local.account_vars.locals.assume_role
  account_name = local.account_vars.locals.account_name
}

# Common inputs for all environments
inputs = {
  cluster_name                 = "${local.cluster_name}"
  cluster_version              = "1.33"
  vpc_id                       = dependency.vpc.outputs.vpc_id
  subnet_ids                   = dependency.vpc.outputs.private_subnets
  tags                         = local.env.tags
  write_kubeconfig             = true
  manage_aws_auth              = true
  manage_cluster_iam_resources = true
  manage_worker_iam_resources  = true
  cluster_endpoint_private_access = values.cluster_endpoint_private_access
  cluster_endpoint_public_access  = values.cluster_endpoint_public_access
  node_security_group_tags = {
    "karpenter.sh/discovery" = "${local.env.master_prefix}-${local.cluster_name}"
  }
  
  node_security_group_additional_rules = {
    ingress_self_all = {
      description = "Node to node all ports/protocols"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      type        = "ingress"
      self        = true
    },
    egress_all = {
      description = "Node all egress"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      type        = "egress"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
  cluster_addons = values.cluster_addons

  eks_managed_node_group_defaults = {
    ami_type = "BOTTLEROCKET_x86_64"
    platform = "bottlerocket"

    use_custom_launch_template = true
    # use module user data template to boostrap
    enable_bootstrap_user_data = true
    # this will get added to the template
    bootstrap_extra_args = <<-EOT
    # extra args added
    [settings.kernel]
    lockdown = "integrity"
    [settings.host-containers.admin]
    enabled = false
    [settings.host-containers.control]
    enabled = true
    EOT

    force_update_version = true
    instance_types       = values.instance_types
    capacity_type        = "SPOT"
    use_name_prefix      = true
    iam_role_additional_policies = {
      AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    }
    update_config = {
      max_unavailable_percentage = 50 # or set `max_unavailable`
    }
    tags = {
      "k8s.io/cluster-autoscaler/enabled"                                         = true
      "k8s.io/cluster-autoscaler/${local.env.master_prefix}-${local.env.project}" = "owned"
    }
    block_device_mappings = {
      root = {
        device_name = "/dev/xvda"
        ebs = {
          volume_size           = 5
          delete_on_termination = true
          encrypted             = true
          kms_key_id            = dependency.kms.outputs.key_arn
        }
      }
      containers = {
        device_name = "/dev/xvdb"
        ebs = {
          volume_size           = 30
          delete_on_termination = true
          encrypted             = true
          kms_key_id            = dependency.kms.outputs.key_arn
        }
      }
    }
  }

  eks_managed_node_groups = {
    infra-node = {
      desired_size = 1
      min_size     = 0
      max_size     = 2
      taints = {
        dedicated = {
          key    = "CriticalAddonsOnly"
          effect = "NO_SCHEDULE"
        }
      }
      labels = {
        environment = local.env.master_prefix
        type        = "infra"
      }
    }
  }
  karpenter_node_group = {
    karpenter = {
      create = true
    }
  }
  access_entries = values.access_entries
  cluster_enabled_log_types = values.cluster_enabled_log_types
  create_aws_auth_configmap = true
  manage_aws_auth_configmap = true
  aws_auth_accounts         = ["${local.account_id}"]
  aws_auth_roles = values.aws_auth_roles
  aws_auth_users = values.aws_auth_users
  create_secretmanager_eks = false
  cluster_encryption_config = {
    resources        = ["secrets"]
    provider_key_arn = dependency.kms.outputs.key_arn
  }
}