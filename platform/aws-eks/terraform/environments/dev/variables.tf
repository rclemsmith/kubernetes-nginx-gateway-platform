variable "aws_region" {
  description = "AWS region for the EKS platform"
  type        = string
  default     = "ap-southeast-2"
}


variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDR ranges allowed to access the EKS public API endpoint"
  type        = list(string)
}
