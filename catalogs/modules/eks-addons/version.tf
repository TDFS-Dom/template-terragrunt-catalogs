terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.79"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.15.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 3.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.4.3"
    }
    bitbucket = {
      source  = "DrFaust92/bitbucket"
      version = ">= 2.47.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

# Configure the Bitbucket Provider
provider "bitbucket" {
  username = var.bitbucket_username
  password = var.bitbucket_password
}

provider "kubernetes" {
  host                   = var.eks_cluster_endpoint
  cluster_ca_certificate = var.eks_cluster_certificate_authority_data != null ? base64decode(var.eks_cluster_certificate_authority_data) : null
  exec {
    api_version = "client.authentication.k8s.io/v1"
    args        = var.eks_cluster_id != null ? var.assume_role != null ? ["eks", "get-token", "--cluster-name", var.eks_cluster_id, "--role-arn", var.assume_role] : ["eks", "get-token", "--cluster-name", var.eks_cluster_id] : null
    command     = "aws"
  }
}
provider "helm" {
  kubernetes = {
    host                   = var.eks_cluster_endpoint
    cluster_ca_certificate = var.eks_cluster_certificate_authority_data != null ? base64decode(var.eks_cluster_certificate_authority_data) : null
    exec = {
      api_version = "client.authentication.k8s.io/v1"
      args        = var.eks_cluster_id != null ? var.assume_role != null ? ["eks", "get-token", "--cluster-name", var.eks_cluster_id, "--role-arn", var.assume_role] : ["eks", "get-token", "--cluster-name", var.eks_cluster_id] : null
      command     = "aws"
    }
  }
}