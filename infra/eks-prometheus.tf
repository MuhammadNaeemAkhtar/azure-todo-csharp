# Create the 'monitoring' namespace in Kubernetes
resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = "monitoring"
  }
}

resource "helm_release" "prometheus" {
    name       = "prometheus"
    chart      = "prometheus"
    repository = "https://prometheus-community.github.io/helm-charts"
    version    = "27.32.0"
    namespace  = kubernetes_namespace.monitoring.metadata[0].name

    set {
      name  = "alertmanager.enabled"
      value = "false"
    }
    set {
      name  = "prometheus-pushgateway.enabled"
      value = "false"
    }
    set {
      name = "kube-state-metrics.enabled"
      value = "true"
    }
    # set {
    #   name = "prometheus-node-exporter.enabled"
    #   value = "true"
    # }
    # set {
    #   name  = "server.enabled"
    #   value = "true"
    # }
    set {
      name  = "server.persistentVolume.enabled"
      value = "false"
    }
}