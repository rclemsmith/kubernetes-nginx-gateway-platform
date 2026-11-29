terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.59, < 7.0"
    }

    kubectl = {
      source  = "hashicorp-oss/kubectl"
      version = "0.1.14"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }

  backend "s3" {
    bucket       = "rclemsmith-k8s-ngf-tfstate-195408554007-0738af24"
    key          = "aws-eks/dev/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
