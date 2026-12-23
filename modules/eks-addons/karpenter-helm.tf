
# ============================================================
# KARPENTER CRD HELM RELEASE
# ============================================================

resource "helm_release" "karpenter_crd" {
  name             = "karpenter-crd"
  namespace        = "kube-system"
  create_namespace = false

  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter-crd"
  version    = var.karpenter_version

  wait    = true
  timeout = 600

  cleanup_on_fail = true
}

# ============================================================
# KARPENTER CONTROLLER HELM RELEASE
# ============================================================

resource "helm_release" "karpenter" {
  name             = "karpenter"
  namespace        = "kube-system"
  create_namespace = false

  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter"
  version    = var.karpenter_version

  wait    = true
  timeout = 600

  cleanup_on_fail = true

  values = [
    yamlencode({
      replicas = 1

      settings = {
        clusterName       = var.cluster_name
        interruptionQueue = module.karpenter.queue_name
      }

      serviceAccount = {
        create = true
        name   = "karpenter"
      }

      controller = {
        resources = {
          requests = {
            cpu    = "100m"
            memory = "256Mi"
          }

          limits = {
            cpu    = "500m"
            memory = "512Mi"
          }
        }
      }
    })
  ]

  depends_on = [
    helm_release.karpenter_crd,
    module.karpenter
  ]
}
