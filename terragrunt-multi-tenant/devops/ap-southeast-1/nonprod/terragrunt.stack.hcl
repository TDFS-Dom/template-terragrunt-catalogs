# Environment: Non-Production
# Region: ap-southeast-1

# Read environment-specific variables
locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract out common variables for reuse
  account_id          = local.account_vars.locals.aws_account_id
  assume_role         = local.account_vars.locals.assume_role
  account_name        = local.account_vars.locals.account_name
  env                 = local.environment_vars.locals
  aws_region          = local.region_vars.locals.aws_region
  devops_cluster_name = "${local.env.master_prefix}-devops"
  acm_certificate     = "arn:aws:acm:ap-southeast-1:634470980732:certificate/e216a48d-af80-47c0-b16d-1062fc2ab785"
  domain_name         = "devops.cardoctor.com.vn"
  dns_zone_id         = "Z005360731YN4ZE5RM167"
}

// ################## VPC (DEV Shared) ##################
// unit "vpc" {
//   path   = "${local.env.master_prefix}-${local.env.project}-vpc"
//   source = "../../../../catalogs/units/vpc"

//   values = {
//     create_vpc         = true
//     name               = "${local.env.master_prefix}-${local.env.project}-vpc"
//     cidr               = "10.0.0.0/16"
//     azs                = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
//     private_subnets    = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
//     public_subnets     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
//     database_subnets   = ["10.0.201.0/24", "10.0.202.0/24", "10.0.203.0/24"]
//     create_database_subnet_group = false
//     enable_nat_gateway = true
//     single_nat_gateway = true
//     tags               = local.env.tags
//     private_subnet_tags = {
//       "karpenter.sh/discovery" = "true"
//     }
//   }
// }

unit "kms" {
  path   = "${local.env.master_prefix}-${local.env.project}-kms"
  source = "../../../../catalogs/units/kms"
  values = {
    account_id = local.account_id
  }
}

unit "s3" {
  path   = "${local.env.master_prefix}-${local.env.project}-s3"
  source = "../../../../catalogs/units/s3"
  values = {
    kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
    s3_bucket_name = "${local.env.project}-s3"
  }
}

unit "ecr" {
  path   = "${local.env.master_prefix}-${local.env.project}-ecr"
  source = "../../../../catalogs/units/ecr"
  values = {
    kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
    image_tag_mutability = "IMMUTABLE"
    image_names = [
      ### IAM ###
      "iam/dev/sec-iam-service",
      "iam/sit/sec-iam-service",
      "iam/uat/sec-iam-service",

      ### ODSCT ###
      "odsct/dev/ct-file-storage",
      "odsct/sit/ct-file-storage",
      "odsct/uat/ct-file-storage",

      ### CMS ###
      "cms/dev/cp-cms-index",
      "cms/sit/cp-cms-index",
      "cms/uat/cp-cms-index",

      ### OCA ###
      "oca/dev/agg-sso-graph",
      "oca/sit/agg-sso-graph",
      "oca/uat/agg-sso-graph",

      "oca/dev/agg-car-omni-portal",
      "oca/sit/agg-car-omni-portal",
      "oca/uat/agg-car-omni-portal",
      
      "oca/dev/agg-cop-graph",
      "oca/sit/agg-cop-graph",
      "oca/uat/agg-cop-graph",

      "oca/dev/agg-garage-app-graph",
      "oca/sit/agg-garage-app-graph",
      "oca/uat/agg-garage-app-graph",
      
      "oca/dev/agg-vendor-soft-graph",
      "oca/sit/agg-vendor-soft-graph",
      "oca/uat/agg-vendor-soft-graph",

      "oca/dev/agg-express-graph",
      "oca/sit/agg-express-graph",
      "oca/uat/agg-express-graph",

      "oca/dev/agg-driverplus-graph",
      "oca/sit/agg-driverplus-graph",
      "oca/uat/agg-driverplus-graph",

      ### CCM ###
      "ccm/dev/cp-ecommerce-order",
      "ccm/sit/cp-ecommerce-order",
      "ccm/uat/cp-ecommerce-order",

      ### BPM ###
      "bpm/dev/cp-bpm-workflow-m",
      "bpm/sit/cp-bpm-workflow-m",
      "bpm/uat/cp-bpm-workflow-m",
      
      "bpm/dev/cp-bpm-cases",
      "bpm/sit/cp-bpm-cases",
      "bpm/uat/cp-bpm-cases",
      
      "bpm/dev/cp-bpm-rules",
      "bpm/sit/cp-bpm-rules",
      "bpm/uat/cp-bpm-rules",

      "bpm/dev/cp-bpm-worker",
      "bpm/sit/cp-bpm-worker",
      "bpm/uat/cp-bpm-worker",

      ### CSAAS ###
      "csaas/dev/ct-saas-tenant",
      "csaas/sit/ct-saas-tenant",
      "csaas/uat/ct-saas-tenant",

      ### ECP ###
      "ecp/dev/cp-erp-hrms-hr",
      "ecp/sit/cp-erp-hrms-hr",
      "ecp/uat/cp-erp-hrms-hr",

      ### MFDS ###
      "mfds/dev/mf-erp-agent",
      "mfds/sit/mf-erp-agent",
      "mfds/uat/mf-erp-agent",
      
      "mfds/dev/mf-express-app",
      "mfds/sit/mf-express-app",
      "mfds/uat/mf-express-app",
      
      "mfds/dev/mf-sales",
      "mfds/sit/mf-sales",
      "mfds/uat/mf-sales",

      "mfds/dev/mf-vendor-portal",
      "mfds/sit/mf-vendor-portal",
      "mfds/uat/mf-vendor-portal",

      ### GFDS ###
      "gfds/dev/gf-erp-agent",
      "gfds/sit/gf-erp-agent",
      "gfds/uat/gf-erp-agent",
      
      "gfds/dev/gf-purchase",
      "gfds/sit/gf-purchase",
      "gfds/uat/gf-purchase",

      "gfds/dev/gf-gms-portal",
      "gfds/sit/gf-gms-portal",
      "gfds/uat/gf-gms-portal",

      "gfds/dev/gf-garage-app",
      "gfds/sit/gf-garage-app",
      "gfds/uat/gf-garage-app",

      "gfds/dev/gf-inventory",
      "gfds/sit/gf-inventory",
      "gfds/uat/gf-inventory",

      ### NH ###
      "nh/dev/ct-conversation-client",
      "nh/sit/ct-conversation-client",
      "nh/uat/ct-conversation-client",

      "nh/dev/ct-notihub-notification",
      "nh/sit/ct-notihub-notification",
      "nh/uat/ct-notihub-notification",
    ]
    max_image_count = 50
    read_write_access_iam = [
      "arn:aws:iam::904233129339:root"
    ]
  }
}

unit "nlb" {
  path   = "${local.env.master_prefix}-${local.env.project}-nlb"
  source = "../../../../catalogs/units/nlb"
  values = {
    s3_config_path = "../${local.env.master_prefix}-${local.env.project}-s3"
    vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
    elb_name = "${local.env.project}-nlb"
    record_name = "argocd"
    dns_zone_id = local.dns_zone_id
    internal = false
    create_dns = true
    access_logs_prefix = "nlb-argocd"
    security_groups = {
      nonprod = {
        name = "nonprod"
        rules = {
          all-outbound = {
            description = "Permit All traffic outbound"
            type        = "egress", from_port = "0", to_port = "0", protocol = "-1"
            cidr_blocks = ["0.0.0.0/0"]
          }
          https-inbound = {
            description = "Permit HTTPS"
            type        = "ingress", from_port = "443", to_port = "443", protocol = "tcp"
            cidr_blocks = ["10.0.0.0/8"]
          }
          http-inbound = {
            description = "Permit HTTP"
            type        = "ingress", from_port = "80", to_port = "80", protocol = "tcp"
            cidr_blocks = ["10.0.0.0/8"]
          }
          allow-all-inbound = {
            description = "Permit All traffic inbound"
            type        = "ingress", from_port = "0", to_port = "0", protocol = "-1"
            cidr_blocks = ["0.0.0.0/0"]
          }
        }
      }
    }
    http_tcp_listeners = {
      "https-443" = {
        port               = 443
        protocol           = "TCP"
        certificate_arn    = local.acm_certificate
        target_group_key   = "nlb-to-alb"
      }
    }
    target_groups = {
      "nlb-to-alb" = {
        name             = "nlb-to-alb"
        backend_protocol = "TCP"
        backend_port     = 443
        target_type      = "alb"
      }
    }
  }
}

################## EKS (DEVOPS AC Cluster) ##################
unit "eks-devops" {
  path   = "${local.env.master_prefix}-${local.env.project}-eks-cluster"
  source = "../../../../catalogs/units/eks-cluster"
  values = {
    cluster_name    = "${local.env.master_prefix}-${local.env.project}"
    vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
    kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
    cluster_endpoint_private_access = true
    cluster_endpoint_public_access  = true
    cluster_enabled_log_types = []
    cluster_addons = {
      "kube-proxy" = {
        most_recent = true
      }
      "coredns" = {
        most_recent = true
        configuration_values = {
          nodeSelector = {
            type = "infra"
          }
        }
      }
      "vpc-cni" = {
        most_recent = true
      }
      "aws-ebs-csi-driver" = {
        most_recent = true
        create_role = true
        configuration_values = {
          controller = {
            nodeSelector = {
              type = "infra"
            }
          }
        }
      }
      "aws-efs-csi-driver" = {
        most_recent = true
        create_role = true
        configuration_values = {
          controller = {
            nodeSelector = {
              type = "infra"
            }
            tolerations = [
              {
                "key" : "CriticalAddonsOnly",
                "operator" : "Exists"
              }
            ]
          }
        }
      }
      "eks-pod-identity-agent" = {
        most_recent = true
        before_compute = true
      }
    }
    aws_auth_roles = [
      {
        rolearn  = "${local.assume_role}"
        username = "${local.account_name}"
        groups   = ["system:masters"]
      },
    ]
    aws_auth_users = [
      {
        rolearn  = "arn:aws:iam::634470980732:user/ducpdd@aggregatoricapaci.com"
        username = "ducpdd@aggregatoricapaci.com"
        groups   = ["system:masters"]
      },
    ]
    instance_types = [
      "t3.xlarge",
      "t2.xlarge",
      "m5a.xlarge",
      "m6a.xlarge",
      "c5a.xlarge",
      "c6a.xlarge",
      "m5.xlarge",
      "m6i.xlarge",
      "c5.xlarge",
      "c6i.xlarge",
      "r5a.xlarge",
      "r6a.xlarge"
    ]
    access_entries = {
      terraform = {
        principal_arn = "arn:aws:iam::634470980732:role/terraform-execute-role"
        type          = "STANDARD"
        policy_associations = {
          terraform = {
            policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
            access_scope = {
              type       = "cluster"
            }
          }
        }
      }
      admin = {
        principal_arn = "arn:aws:iam::634470980732:user/ducpdd@aggregatoricapaci.com"
        type          = "STANDARD"
        policy_associations = {
          admin = {
            policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
            access_scope = {
              type       = "cluster"
            }
          }
        }
      }
    }
  }
}

unit "eks-addons-devops" {
  path   = "${local.env.master_prefix}-${local.env.project}-eks-addons"
  source = "../../../../catalogs/units/eks-addons"
  values = {
    eks_config_path = "../${local.env.master_prefix}-${local.env.project}-eks-cluster"
    kms_config_path = "../${local.env.master_prefix}-${local.env.project}-kms"
    vpc_config_path = "../${local.env.master_prefix}-${local.env.project}-vpc"
    bitbucket_repo = {
      name = "${local.env.master_prefix}-${local.env.project}-argocd-infra"
    }
    argocd = {
      url = "https://argocd.${local.domain_name}"
    }
    assume_role = "${local.assume_role}"
    bitbucket_workspace             = "swohn"
    create_cilium                   = false
    create_argocd                   = true
    create_metrics_server           = true
    create_bitbucket_repo           = true
    create_cluster_autoscaler       = true
    create_external_secrets         = true
    create_aws_lb_controller        = true
    create_node_termination_handler = true
    create_karpenter_controller     = true
    create_crossplane               = true
    hostname                        = "argocd.${local.domain_name}"
    domain_name                     = "https://argocd.${local.domain_name}"
    acm_certificate                 = "${local.acm_certificate}"
    alb_group_name                  = "${local.env.project}"
    alb_name                        = "${local.env.master_prefix}-${local.env.project}-alb"
    alb_cidr                        = "0.0.0.0/0"
    container_registry_default      = "634470980732.dkr.ecr.ap-southeast-1.amazonaws.com"
    aws_lb_controller_helm_config = {
      aws_lb_controller = {
        name                       = "aws-load-balancer-controller"
        version                    = "1.13.3"
        repository                 = "https://registry.devops.cardoctor.com.vn/repository/non-prod-swohn-hosted-helm"
        chart                      = "aws-load-balancer-controller"
        irsa_role_arn              = null
      }
    }
    argocd_helm_config = {
      argocd     = {
      name       = "argo-cd"
      chart      = "argo-cd"
      repository = "https://registry.devops.cardoctor.com.vn/repository/non-prod-swohn-hosted-helm"
      version    = "8.1.2"
      }
      argocd_app = {
      name       = "argocd-apps"
      chart      = "argocd-apps"
      repository = "https://argoproj.github.io/argo-helm"
      version    = "2.0.2"
      }
    }
  }
}
