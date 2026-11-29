
locals {
  aws_lbc_name      = "aws-load-balancer-controller"
  aws_lbc_namespace = "kube-system"
  aws_lbc_version   = "3.6.3"
}

# Official AWS Load Balancer Controller IAM permissions
resource "aws_iam_policy" "aws_load_balancer_controller" {
  name        = "AWSLoadBalancerControllerIAMPolicy"
  description = "IAM permissions for AWS Load Balancer Controller"

  policy = file(
    "${path.module}/iam/aws-load-balancer-controller-policy.json"
  )
}

# Dedicated IAM role for EKS Pod Identity
resource "aws_iam_role" "aws_load_balancer_controller" {
  name = "AmazonEKSLoadBalancerControllerRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "pods.eks.amazonaws.com"
      }

      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]
    }]
  })
}

# Attach AWS permissions to the controller role
resource "aws_iam_role_policy_attachment" "aws_load_balancer_controller" {
  role       = aws_iam_role.aws_load_balancer_controller.name
  policy_arn = aws_iam_policy.aws_load_balancer_controller.arn
}

# Associate the IAM role with the controller's Kubernetes service account
resource "aws_eks_pod_identity_association" "aws_load_balancer_controller" {
  cluster_name    = "ngf-platform-dev"
  namespace       = local.aws_lbc_namespace
  service_account = local.aws_lbc_name
  role_arn        = aws_iam_role.aws_load_balancer_controller.arn
}

# Install AWS Load Balancer Controller
resource "helm_release" "aws_load_balancer_controller" {
  name       = local.aws_lbc_name
  namespace  = local.aws_lbc_namespace
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = local.aws_lbc_version

  wait    = true
  timeout = 600

  values = [
    yamlencode({
      clusterName = local.cluster_name
      region      = var.aws_region
      vpcId       = module.vpc.vpc_id

      serviceAccount = {
        create = true
        name   = local.aws_lbc_name
      }
    })
  ]

  depends_on = [
    aws_iam_role_policy_attachment.aws_load_balancer_controller,
    aws_eks_pod_identity_association.aws_load_balancer_controller
  ]
}
