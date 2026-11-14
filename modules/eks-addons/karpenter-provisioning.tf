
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
      nodeRoleName = aws_iam_role.karpenter_node.name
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

    aws_iam_role_policy_attachment.karpenter_node_cni,
    aws_iam_role_policy_attachment.karpenter_node_worker,
    aws_iam_role_policy_attachment.karpenter_node_ecr,
    aws_iam_role_policy_attachment.karpenter_node_ssm
  ]
}
