
locals {
  cluster_name = "ngf-platform-dev"
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = local.cluster_name
  kubernetes_version = "1.37"

  vpc_id = module.vpc.vpc_id

  # EKS control plane network interfaces use private subnets.
  control_plane_subnet_ids = module.vpc.private_subnets

  # Managed worker nodes use public subnets to avoid NAT Gateway costs.
  subnet_ids = module.vpc.public_subnets

  # Restrict public Kubernetes API access to the caller's IP.
  endpoint_public_access       = true
  endpoint_private_access      = true
  endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs

  enable_cluster_creator_admin_permissions = true

  addons = {
    coredns = {}

    eks-pod-identity-agent = {
      before_compute = true
    }

    kube-proxy = {}

    vpc-cni = {
      before_compute = true
    }
  }

  eks_managed_node_groups = {
    dev = {
      name                       = "ngf-platform-dev-nodes"
      ami_type                   = "AL2023_x86_64_STANDARD"
      instance_types             = ["c7i-flex.large"]
      capacity_type              = "ON_DEMAND"
      use_custom_launch_template = false
      min_size                   = 2
      max_size                   = 2
      desired_size               = 2
    }
  }

  tags = {
    Project     = "kubernetes-nginx-gateway-platform"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
