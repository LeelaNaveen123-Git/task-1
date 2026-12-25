# ============================================================
# AWS LOAD BALANCER CONTROLLER
# ============================================================

# IAM role, controller policy and Pod Identity association
module "aws_lb_controller_pod_identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "2.11.0"

  name                            = "${var.cluster_name}-aws-lbc"
  attach_aws_lb_controller_policy = true

  associations = {
    this = {
      cluster_name    = var.cluster_name
      namespace       = "kube-system"
      service_account = "aws-load-balancer-controller"
    }
  }

  tags = var.common_tags
}

# Permission missing from the module's policy
resource "aws_iam_role_policy" "lbc_sg_quota" {
  name = "validate-sg-quotas"
  role = module.aws_lb_controller_pod_identity.iam_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "ec2:ValidateSecurityGroupQuotasForInterface"
      Resource = "*"
    }]
  })
}

resource "helm_release" "aws_load_balancer_controller" {
  name       = "aws-load-balancer-controller"
  namespace  = "kube-system"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = var.aws_load_balancer_controller_version

  wait            = true
  timeout         = 600
  cleanup_on_fail = true

  values = [
    yamlencode({
      clusterName  = var.cluster_name
      region       = var.region
      vpcId        = var.vpc_id
      replicaCount = 1 # dev only

      serviceAccount = {
        create = true
        name   = "aws-load-balancer-controller"
      }
    })
  ]

  depends_on = [
    module.aws_lb_controller_pod_identity,
    aws_iam_role_policy.lbc_sg_quota
  ]
}