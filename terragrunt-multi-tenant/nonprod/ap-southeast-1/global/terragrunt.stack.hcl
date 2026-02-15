# Cognito User Pool Stack Configuration
# Environment: Non-Production
# Region: ap-southeast-1

# Read environment-specific variables
locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract out common variables for reuse
  env               = local.environment_vars.locals
  aws_region        = local.region_vars.locals.aws_region
  assume_role       = local.account_vars.locals.assume_role
  account_id        = local.account_vars.locals.aws_account_id
  account_name      = local.account_vars.locals.account_name
  ac_cluster_name   = "${local.env.master_prefix}-ac"
  saas_acm_certificate   = "arn:aws:acm:ap-southeast-1:904233129339:certificate/37d5db40-5393-43e9-a93b-f42ec596ec38"
  saas_domain_name       = "nonprod.cardoctor.com.vn"
  saas_dns_zone_id       = "Z053853922KBPEE4BP0WJ"
  // ac_acm_certificate   = "arn:aws:acm:us-east-1:904233129339:certificate/12e41530-0ed4-4521-81eb-5c60ce6d6c09"
  ac_acm_certificate   = "arn:aws:acm:ap-southeast-1:904233129339:certificate/563e6beb-8ec2-42d6-8e1c-72688698ef35"
  ac_domain_name       = "nonprod.aggregatoricapaci.com"
  ac_dns_zone_id       = "Z042452817NL87T068AUS"
}


################################################################################################################
########################################## VPC (DEV Shared)####################################################
################################################################################################################
// stack "dev" {
//   source = "../dev/"
//   path   = "dev-stack"
// }
// stack "sit" {
//   source = "../sit/"
//   path   = "sit-stack"
// }
// stack "uat" {
//   source = "../uat/"
//   path   = "uat-stack"
// }



unit "vpc" {
  path   = "${local.env.master_prefix}-swohn-vpc"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/vpc"
  values = {
    create_vpc         = true
    name               = "${local.env.master_prefix}-swohn-vpc"
    cidr               = "10.0.0.0/16"
    azs                = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
    private_subnets    = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24", "10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
    public_subnets     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
    database_subnets   = ["10.0.201.0/24", "10.0.202.0/24", "10.0.203.0/24"]
    create_database_subnet_group = true
    enable_nat_gateway = true
    single_nat_gateway = true
    tags               = local.env.tags
    private_subnet_tags = {
      "karpenter.sh/discovery" = "true"
      "cilium.io/enable" = "true"
    }
  }
}

########################################## KMS (DEV AC)########################################################

unit "kms" {
  path   = "${local.env.master_prefix}-swohn-kms"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/kms"
  values = {
    account_id = local.account_id
  }
}


// // ################################################################################################################
// // ##################################### LOAD BALANCER (DEV)##################################################
// // ################################################################################################################


// unit "msk" {
//   path   = "${local.env.master_prefix}-${local.env.project}-msk"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/msk"
  
//   values = {
//     vpc_config_path = "../${local.env.master_prefix}-swohn-vpc"
//     # Global MSK configuration
//     create_msk                          = true
//     no_prefix_postfix_cluster_name     = false
//     master_prefix                      = "${local.env.master_prefix}-${local.env.project}"
//     aws_region                         = local.aws_region
//     assume_role                        = local.assume_role
//     tags                              = local.env.tags
    
//     # Sample MSK cluster with minimum resources using t3.small instances
//     msk_clusters = {
//       "cluster" = {
//         kafka_version          = "3.9.x"             # Use supported version  
//         number_of_broker_nodes = 2               # Minimum for Multi-AZ (requires 3 subnets)
//         instance_type          = "kafka.t3.small"  # Minimum resource instance type
//         ebs_volume_size        = 100                   # Minimum EBS volume size in GiB
//         # client_subnets will use VPC private subnets by default
//         security_groups        = [] # Optional: Will create default security group if empty
//         encryption_config = {
//           encryption_in_transit_client_broker = "TLS"  # Allows both TLS and plaintext
//           encryption_in_transit_in_cluster    = true            # Disable to reduce overhead
//           encryption_at_rest_kms_key_id      = null             # Will create a new KMS key
//         }
        
//         monitoring_config = {
//           enhanced_monitoring   = "DEFAULT"     # Minimal monitoring
//           jmx_exporter_enabled = false         # Disable to save resources
//           node_exporter_enabled = false        # Disable to save resources
//         }
        
//         logging_config = {
//           cloudwatch_logs_enabled = false      # Disable to save costs
//           firehose_logs_enabled  = false       # Disable to save costs
//           s3_logs_enabled        = false       # Disable to save costs
//         }
        
//         client_authentication = {
//           sasl_scram_enabled      = true     # Disable for simplicity
//           sasl_iam_enabled        = false     # Disable for simplicity
//           unauthenticated_enabled = false      # Required for TLS_PLAINTEXT (dev only)
//         }
        
//         storage_mode = "LOCAL"                 # Use local storage (more cost-effective)
        
//         tags = local.env.tags
//       }
//     }
//   }
// }



// unit "nlb" {
//   path   = "${local.env.master_prefix}-${local.env.project}-nlb"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/nlb"
//   values = {
//     s3_config_path = "../${local.env.master_prefix}-${local.env.project}-s3"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     elb_name = "${local.env.project}-nlb"
//     record_name = "argocd"
//     dns_zone_id = local.ac_dns_zone_id
//     internal = false
//     create_dns = true
//     access_logs_prefix = "nlb"
//     s3_bucket_name = "${local.env.master_prefix}-${local.env.project}-nlb-logs"
//     security_groups = {
//       nonprod = {
//         name = "nonprod"
//         rules = {
//           all-outbound = {
//             description = "Permit All traffic outbound"
//             type        = "egress", from_port = "0", to_port = "0", protocol = "-1"
//             cidr_blocks = ["0.0.0.0/0"]
//           }
//           https-inbound = {
//             description = "Permit HTTPS"
//             type        = "ingress", from_port = "443", to_port = "443", protocol = "tcp"
//             cidr_blocks = ["10.0.0.0/8"]
//           }
//           http-inbound = {
//             description = "Permit HTTP"
//             type        = "ingress", from_port = "80", to_port = "80", protocol = "tcp"
//             cidr_blocks = ["10.0.0.0/8"]
//           }
//           allow-all-inbound = {
//             description = "Permit All traffic inbound"
//             type        = "ingress", from_port = "0", to_port = "0", protocol = "-1"
//             cidr_blocks = ["0.0.0.0/0"]
//           }
//         }
//       }
//     }
//     http_tcp_listeners = {
//       "https-443" = {
//         port               = 443
//         protocol           = "TCP"
//         certificate_arn    = local.ac_acm_certificate
//         target_group_key   = "nlb-to-alb"
//       }
//     }
//     target_groups = {
//       "nlb-to-alb" = {
//         name             = "nlb-to-alb"
//         backend_protocol = "TCP"
//         backend_port     = 443
//         target_type      = "alb"
//       }
//     }
//   }
// }

// unit "nlb-saas" {
//   path   = "${local.env.master_prefix}-${local.env.project}-nlb-saas"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/nlb"
//   values = {
//     s3_config_path = "../${local.env.master_prefix}-${local.env.project}-s3"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     elb_name = "${local.env.project}-nlb-saas"
//     record_name = "argocd"
//     dns_zone_id = local.saas_dns_zone_id
//     internal = false
//     create_dns = true
//     access_logs_prefix = "nlb"
//     s3_bucket_name = "${local.env.master_prefix}-${local.env.project}-nlb-saas-logs"
//     security_groups = {
//       nonprod-saas = {
//         name = "nonprod-saas"
//         rules = {
//           all-outbound = {
//             description = "Permit All traffic outbound"
//             type        = "egress", from_port = "0", to_port = "0", protocol = "-1"
//             cidr_blocks = ["0.0.0.0/0"]
//           }
//           https-inbound = {
//             description = "Permit HTTPS"
//             type        = "ingress", from_port = "443", to_port = "443", protocol = "tcp"
//             cidr_blocks = ["10.0.0.0/8"]
//           }
//           http-inbound = {
//             description = "Permit HTTP"
//             type        = "ingress", from_port = "80", to_port = "80", protocol = "tcp"
//             cidr_blocks = ["10.0.0.0/8"]
//           }
//           allow-all-inbound = {
//             description = "Permit All traffic inbound"
//             type        = "ingress", from_port = "0", to_port = "0", protocol = "-1"
//             cidr_blocks = ["0.0.0.0/0"]
//           }
//         }
//       }
//     }
//     http_tcp_listeners = {
//       "https-443" = {
//         port               = 443
//         protocol           = "TCP"
//         certificate_arn    = local.saas_acm_certificate
//         target_group_key   = "nlb-to-alb-saas"
//       }
//     }
//     target_groups = {
//       "nlb-to-alb-saas" = {
//         name             = "nlb-to-alb-saas"
//         backend_protocol = "TCP"
//         backend_port     = 443
//         target_type      = "alb"
//       }
//     }
//   }
// }

// // // ################################################################################################################
// // // ########################################## SG (DEV AC)########################################################
// // // ################################################################################################################



// unit "share-sg" {
//   path   = "${local.env.master_prefix}-${local.env.project}-sg-share"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/sg/share"
//   values = {
//     name = "${local.env.master_prefix}-${local.env.project}-sg"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     eks_config_path = "../${local.env.master_prefix}-${local.env.project}-eks-cluster"
//     rds_config_path = "../${local.env.master_prefix}-${local.env.project}-rds"
//     name = "${local.env.master_prefix}-${local.env.project}-sg"
//   }
// }

// unit "rds-sg" {
//   path   = "${local.env.master_prefix}-${local.env.project}-sg-rds"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/sg/rds"
//   values = {
//     name = "${local.env.master_prefix}-${local.env.project}-sg-rds"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     rds_config_path = "../${local.env.master_prefix}-${local.env.project}-rds"
//     eks_config_path = "../${local.env.master_prefix}-${local.env.project}-eks-cluster"
//     name = "${local.env.master_prefix}-${local.env.project}-sg-db"
//   }
// }





// // // ################################################################################################################
// // // ########################################## Storage (DEV AC)########################################################
// // // ################################################################################################################




// unit "rds" {
//   path   = "${local.env.master_prefix}-${local.env.project}-rds"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/rds"
//   values = {
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
//     eks_config_path = "../${local.env.master_prefix}-${local.env.project}-eks-cluster"
//     rds_sg_config_path = "../${local.env.master_prefix}-${local.env.project}-sg-rds"
//     db_instance_identifier = "${local.env.master_prefix}-${local.env.project}-rds"
//   }
// }

// unit "redis" {
//   path   = "${local.env.master_prefix}-${local.env.project}-redis"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/redis"
//   values = {
//     name = "${local.env.master_prefix}-${local.env.project}-redis"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     rds_sg_config_path = "../${local.env.master_prefix}-${local.env.project}-sg-rds"
//     kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
//     eks_config_path = "../${local.env.master_prefix}-${local.env.project}-eks-cluster"

//     values = {
//       name = "${local.env.master_prefix}-${local.env.project}-redis"
//     } 
//   }
// }
// // ##################################################################################################################
// // ####################################### EKS (NONPROD AC Cluster)####################################################
// // ################################################################################################################




// unit "eks-ac" {
//   path   = "${local.env.master_prefix}-${local.env.project}-eks-cluster"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/eks-cluster"
//   values = {
//     cluster_name    = "${local.env.master_prefix}-${local.env.project}"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
//     cluster_endpoint_private_access = true
//     cluster_endpoint_public_access  = true
//     cluster_enabled_log_types = []
//     cluster_addons = {
//      "kube-proxy" = {
//         most_recent = true
//       }
//       "coredns" = {
//         most_recent = true
//       }
//       "vpc-cni" = {
//         most_recent = true
//         before_compute = true
//       }
//       "aws-ebs-csi-driver" = {
//         most_recent = true
//         create_role = true
//         configuration_values = {
//           controller = {
//             nodeSelector = {
//               type = "infra"
//             }
//             tolerations = [
//               {
//                 "key" : "CriticalAddonsOnly",
//                 "operator" : "Exists"
//               }
//             ]
//           }
//         }
//       }
//       "aws-efs-csi-driver" = {
//         most_recent = true
//         create_role = true
//         configuration_values = {
//           controller = {
//             nodeSelector = {
//               type = "infra"
//             }
//             tolerations = [
//               {
//                 "key" : "CriticalAddonsOnly",
//                 "operator" : "Exists"
//               }
//             ]
//           }
//         }
//       }
//       "eks-pod-identity-agent" = {
//         most_recent = true
//         before_compute = true
//       }
//     }
//     aws_auth_roles = [
//       {
//         rolearn  = "${local.assume_role}"
//         username = "${local.account_name}"
//         groups   = ["system:masters"]
//       },
//     ]
//     aws_auth_users = [
//       {
//         rolearn  = "arn:aws:iam::${local.account_id}:user/ducpdd"
//         username = "ducpdd"
//         groups   = ["system:masters"]
//       },
//     ]
//     instance_types = ["c5a.xlarge", "c6i.xlarge", "c6a.xlarge", "m5.xlarge"]
//     access_entries = {
//       terraform = {
//         principal_arn = "arn:aws:iam::${local.account_id}:role/terraform-execution-role"
//         type          = "STANDARD"
//         policy_associations = {
//           terraform = {
//             policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
//             access_scope = {
//               type       = "cluster"
//             }
//           }
//         }
//       }
//       admin = {
//         principal_arn = "arn:aws:iam::${local.account_id}:user/ducpdd"
//         type          = "STANDARD"
//         policy_associations = {
//           admin = {
//             policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
//             access_scope = {
//               type       = "cluster"
//             }
//           }
//         }
//       }
//       karpenter_controller = {
//         principal_arn = "arn:aws:iam::${local.account_id}:role/nonprod-swohn-karpenter-controller-role"
//         type          = "EC2_LINUX"
//       }
//       karpenter_node_group = {
//         principal_arn = "arn:aws:iam::${local.account_id}:role/nonprod-swohn-karpenter-eks-node-group"
//         type          = "EC2_LINUX"
//       }
//     }
//   }
// }

// unit "eks-addons-ac" {
//   path   = "${local.env.master_prefix}-${local.env.project}-eks-addons"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/eks-addons"
//   values = {
//     eks_config_path = "../${local.env.master_prefix}-${local.env.project}-eks-cluster"
//     alb_config_path = "../${local.env.master_prefix}-${local.env.project}-alb"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
//     bitbucket_repo = {
//       name = "${local.env.master_prefix}-${local.env.project}-argocd-infra"
//     }
//     argocd = {
//       url = "https://argocd.${local.ac_domain_name}"
//     }
//     assume_role = "${local.assume_role}"
//     bitbucket_workspace             = "swohn"
//     create_cilium                   = true
//     create_argocd                   = true
//     create_metrics_server           = true
//     create_bitbucket_repo           = true
//     create_cluster_autoscaler       = true
//     create_external_secrets         = true
//     create_aws_lb_controller        = true
//     create_node_termination_handler = true
//     create_karpenter_controller     = true
//     create_crossplane               = true
//     hostname                        = "argocd.${local.ac_domain_name}"
//     domain_name                     = "https://argocd.${local.ac_domain_name}"
//     acm_certificate                 = "${local.ac_acm_certificate}"
//     alb_group_name                  = "${local.env.master_prefix}-${local.env.project}"
//     alb_name                        = "${local.env.master_prefix}-${local.env.project}-alb"
//     container_registry_default      = "634470980732.dkr.ecr.ap-southeast-1.amazonaws.com"
//     alb_cidr                        = "0.0.0.0/0"
//     tolerations_default = [
//       {
//         key = "CriticalAddonsOnly"
//         operator = "Exists"
//       }
//     ]
//     node_selector_default = "type: infra"
//     aws_lb_controller_helm_config = {
//       aws_lb_controller = {
//         name                       = "aws-load-balancer-controller"
//         version                    = "1.13.3"
//         repository                 = "https://registry.devops.cardoctor.com.vn/repository/non-prod-swohn-hosted-helm"
//         chart                      = "aws-load-balancer-controller"
//         irsa_role_arn              = null
//       }
//     }
//     argocd_helm_config = {
//       argocd     = {
//       name       = "argo-cd"
//       chart      = "argo-cd"
//       repository = "https://registry.devops.cardoctor.com.vn/repository/non-prod-swohn-hosted-helm"
//       version    = "8.1.2"
//       }
//       argocd_app = {
//       name       = "argocd-apps"
//       chart      = "argocd-apps"
//       repository = "https://argoproj.github.io/argo-helm"
//       version    = "2.0.2"
//       }
//     }
//   }
// }


// // // // ##################################################################################################################
// // // // ####################################### EKS (SaaS Cluster)####################################################
// // // // ################################################################################################################



// unit "eks-saas-ac" {
//   path   = "${local.env.master_prefix}-${local.env.project}-eks-saas-cluster"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/eks-cluster"
//   values = {
//     cluster_name    = "${local.env.master_prefix}-${local.env.project}-saas"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
//     cluster_endpoint_private_access = true
//     cluster_endpoint_public_access  = true
//     cluster_enabled_log_types = []
//     cluster_addons = {
//      "kube-proxy" = {
//         most_recent = true
//       }
//       "coredns" = {
//         most_recent = true
//       }
//       "vpc-cni" = {
//         most_recent = true
//         before_compute = true
//       }
//       "aws-ebs-csi-driver" = {
//         most_recent = true
//         create_role = true
//         configuration_values = {
//           controller = {
//             nodeSelector = {
//               type = "infra"
//             }
//           }
//         }
//       }
//       "aws-efs-csi-driver" = {
//         most_recent = true
//         create_role = true
//         configuration_values = {
//           controller = {
//             nodeSelector = {
//               type = "infra"
//             }
//             tolerations = [
//               {
//                 "key" : "CriticalAddonsOnly",
//                 "operator" : "Exists"
//               }
//             ]
//           }
//         }
//       }
//       "eks-pod-identity-agent" = {
//         most_recent = true
//         before_compute = true
//       }
//     }
//     aws_auth_roles = [
//       {
//         rolearn  = "${local.assume_role}"
//         username = "${local.account_name}"
//         groups   = ["system:masters"]
//       },
//     ]
//     aws_auth_users = [
//       {
//         rolearn  = "arn:aws:iam::${local.account_id}:user/ducpdd"
//         username = "ducpdd"
//         groups   = ["system:masters"]
//       },
//     ]
//     instance_types = ["c5a.xlarge", "c6i.xlarge", "c6a.xlarge", "m5.xlarge"]
//     access_entries = {
//       terraform = {
//         principal_arn = "arn:aws:iam::${local.account_id}:role/terraform-execution-role"
//         type          = "STANDARD"
//         policy_associations = {
//           terraform = {
//             policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
//             access_scope = {
//               type       = "cluster"
//             }
//           }
//         }
//       }
//       admin = {
//         principal_arn = "arn:aws:iam::${local.account_id}:user/ducpdd"
//         type          = "STANDARD"
//         policy_associations = {
//           admin = {
//             policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
//             access_scope = {
//               type       = "cluster"
//             }
//           }
//         }
//       }
//       karpenter_controller = {
//         principal_arn = "arn:aws:iam::${local.account_id}:role/nonprod-swohn-saas-karpenter-controller-role"
//         type          = "EC2_LINUX"
//       }
//       karpenter_node_group = {
//         principal_arn = "arn:aws:iam::${local.account_id}:role/nonprod-swohn-saas-karpenter-eks-node-group"
//         type          = "EC2_LINUX"
//       }
//     }
//   }
// }

// unit "eks-addons-saas-ac" {
//   path   = "${local.env.master_prefix}-${local.env.project}-eks-addons-saas-ac"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/eks-addons"
//   values = {
//     eks_config_path = "../${local.env.master_prefix}-${local.env.project}-eks-saas-cluster"
//     alb_config_path = "../${local.env.master_prefix}-${local.env.project}-alb"
//     vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
//     kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
//     bitbucket_repo = {
//       name = "${local.env.master_prefix}-${local.env.project}-argocd-saas-infra"
//     }
//     argocd = {
//       url = "https://argocd.${local.saas_domain_name}"
//     }
//     assume_role = "${local.assume_role}"
//     bitbucket_workspace             = "swohn"
//     create_cilium                   = true
//     create_crossplane               = true
//     create_argocd                   = true
//     create_metrics_server           = true
//     create_bitbucket_repo           = true
//     create_cluster_autoscaler       = true
//     create_external_secrets         = true
//     create_aws_lb_controller        = true
//     create_node_termination_handler = true
//     create_karpenter_controller     = true
//     hostname                        = "argocd.${local.saas_domain_name}"
//     domain_name                     = "https://argocd.${local.saas_domain_name}"
//     acm_certificate                 = "${local.saas_acm_certificate}"
//     alb_group_name                  = "${local.env.master_prefix}-${local.env.project}"
//     alb_name                        = "${local.env.master_prefix}-${local.env.project}-saas-alb"
//     container_registry_default      = "634470980732.dkr.ecr.ap-southeast-1.amazonaws.com"
//     alb_cidr                        = "0.0.0.0/0"
//     tolerations_default = [
//       {
//         key = "CriticalAddonsOnly"
//         operator = "Exists"
//       }
//     ]
//     node_selector_default = "type: infra"
//     aws_lb_controller_helm_config = {
//       aws_lb_controller = {
//         name                       = "aws-load-balancer-controller"
//         version                    = "1.13.3"
//         repository                 = "https://registry.devops.cardoctor.com.vn/repository/non-prod-swohn-hosted-helm"
//         chart                      = "aws-load-balancer-controller"
//         irsa_role_arn              = null
//       }
//     }
//     argocd_helm_config = {
//       argocd     = {
//       name       = "argo-cd"
//       chart      = "argo-cd"
//       repository = "https://registry.devops.cardoctor.com.vn/repository/non-prod-swohn-hosted-helm"
//       version    = "8.1.2"
//       }
//       argocd_app = {
//       name       = "argocd-apps"
//       chart      = "argocd-apps"
//       repository = "https://argoproj.github.io/argo-helm"
//       version    = "2.0.2"
//       }
//     }
//   }
// }