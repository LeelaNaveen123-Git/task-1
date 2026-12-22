
# ============================================================
# KARPENTER PROVISIONING RESOURCES
# ============================================================
# Installs EC2NodeClass and NodePool using a local Helm chart.
#
# This avoids Terraform Kubernetes provider CRD discovery
# errors during terraform plan.
# ============================================================

resource "helm_release" "karpenter_resources" {
  name      = "karpenter-resources"
  namespace = "kube-system"

  chart = "${path.module}/karpenter-resources"

  wait    = true
  timeout = 600

  cleanup_on_fail = true

  values = [
    yamlencode({
      clusterName  = var.cluster_name
      nodeRoleName = module.karpenter.node_iam_role_name
      amiAlias     = "al2023@latest"

      commonTags = var.common_tags

      nodePool = {
        instanceCategories = ["c", "m", "r"]
        capacityTypes      = ["on-demand", "spot"]
        architectures      = ["amd64"]

        cpuLimit = "100"

        consolidationPolicy = "WhenEmptyOrUnderutilized"
        consolidateAfter    = "1m"
      }
    })
  ]

  depends_on = [
    helm_release.karpenter_crd,
    helm_release.karpenter,
    module.karpenter
  ]
}
