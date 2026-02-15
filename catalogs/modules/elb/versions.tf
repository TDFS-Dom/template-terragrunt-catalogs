terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.1.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.5.1"
    }
    dns = {
      source  = "hashicorp/dns"
      version = ">= 3.3.2"
    }
  }
}
