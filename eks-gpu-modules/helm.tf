resource "helm_release" "lbc" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"
  version    = "3.6.3"

  set = [
    {
      name  = "serviceAccount.create"
      value = "false"
    },

    {
      name  = "serviceAccount.name"
      value = kubernetes_service_account_v1.lbc_sa.metadata[0].name
    },

    {
      name  = "clusterName"
      value = aws_eks_cluster.eks_cluster.name
    },

    {
      name  = "region"
      value = var.aws_region
    },

    {
      name  = "vpcId"
      value = module.vpc.vpc_id
    },
    {
      name  = "nodeSelector.workload-type"
      value = "system"
    },
    {
      name  = "tolerations[0].key"
      value = "workload-type"
    },
    {
      name  = "tolerations[0].operator"
      value = "Equal"
    },
    {
      name  = "tolerations[0].value"
      value = "system"
    },
    {
      name  = "tolerations[0].effect"
      value = "NoSchedule"
    },

    {
      name  = "topologySpreadConstraints[0].maxSkew"
      value = "1"
    },
    {
      name  = "topologySpreadConstraints[0].topologyKey"
      value = "kubernetes.io/hostname"
    },
    {
      name  = "topologySpreadConstraints[0].whenUnsatisfiable"
      value = "DoNotSchedule"
    },
    {
      name  = "topologySpreadConstraints[0].labelSelector.matchLabels.app\\.kubernetes\\.io/name"
      value = "aws-load-balancer-controller"
    }
  ]

  #disable_openapi_validation = true

  depends_on = [
    aws_iam_role_policy_attachment.lbc,
    aws_eks_node_group.system,
    kubernetes_service_account_v1.lbc_sa
  ]
}

resource "helm_release" "nvidia_device_plugin" {
  name       = "nvidia-device-plugin"
  repository = "https://nvidia.github.io/k8s-device-plugin"
  chart      = "nvidia-device-plugin"
  namespace  = "kube-system"
  version    = "0.19.3"

  set = [
    {
      name  = "nodeSelector.workload-type"
      value = "gpu"
    },
    {
      name  = "tolerations[0].key"
      value = "nvidia.com/gpu"
    },
    {
      name  = "tolerations[0].operator"
      value = "Exists"
    },
    {
      name  = "tolerations[0].effect"
      value = "NoSchedule"
    }
  ]

  depends_on = [
    aws_eks_node_group.gpu
  ]
}