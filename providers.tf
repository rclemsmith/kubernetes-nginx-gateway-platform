provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "kubernetes-nginx-gateway-platform"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}
