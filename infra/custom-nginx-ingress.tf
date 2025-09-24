resource "kubernetes_namespace" "nginx_namespace" {
  metadata {
    name = "ingress-nginx"
  }
  lifecycle {
    ignore_changes = [ metadata[0].labels ]
  }
  depends_on = [ azurerm_kubernetes_cluster.aks ]
}

resource "helm_release" "nginx_controller" {
    name          = "nginx-controller" 
    chart         = "ingress-nginx"
    repository    = "https://kubernetes.github.io/ingress-nginx"
    version       = "4.13.2"
    namespace     = "ingress-nginx"
    create_namespace = true

    set {
        name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/azure-load-balancer-health-probe-request-path"
        value = "/healthz"
    }

    depends_on = [ azurerm_kubernetes_cluster.aks ]
}