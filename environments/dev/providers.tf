
# ============================================================
# AWS PROVIDER
# ============================================================

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.common_tags
  }
}

# ============================================================
# EKS CLUSTER DATA SOURCE
# ============================================================

data "aws_eks_cluster" "target" {
  count = var.deploy_eks_addons ? 1 : 0

  name = var.eks_addons_cluster_name
}

# ============================================================
# HELM PROVIDER
# ============================================================

provider "helm" {
  kubernetes = {
    host = var.deploy_eks_addons ? (
      data.aws_eks_cluster.target[0].endpoint
    ) : "https://127.0.0.1:65535"

    cluster_ca_certificate = var.deploy_eks_addons ? (
      base64decode(
        data.aws_eks_cluster.target[0].certificate_authority[0].data
      )
    ) : null

    exec = {
      api_version = "client.authentication.k8s.io/v1"
      command     = "aws"

      args = [
        "eks",
        "get-token",
        "--cluster-name",
        var.eks_addons_cluster_name,
        "--region",
        var.aws_region
      ]
    }
  }
}

# ============================================================
# KUBERNETES PROVIDER
# ============================================================

provider "kubernetes" {
  host = var.deploy_eks_addons ? (
    data.aws_eks_cluster.target[0].endpoint
  ) : "https://127.0.0.1:65535"

  cluster_ca_certificate = var.deploy_eks_addons ? (
    base64decode(
      data.aws_eks_cluster.target[0].certificate_authority[0].data
    )
  ) : null

  exec {
    api_version = "client.authentication.k8s.io/v1"
    command     = "aws"

    args = [
      "eks",
      "get-token",
      "--cluster-name",
      var.eks_addons_cluster_name,
      "--region",
      var.aws_region
    ]
  }
}
