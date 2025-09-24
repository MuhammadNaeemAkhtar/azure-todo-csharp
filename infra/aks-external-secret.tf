
# Ref: https://artifacthub.io/packages/helm/external-secrets-operator/external-secrets
resource "helm_release" "external_secret" {
  name = "external-secrets"
  repository = "https://charts.external-secrets.io"
  chart = "external-secrets"
  version = "0.19.2"
  namespace = "external-secrets"
  create_namespace = true
  depends_on = [ azurerm_kubernetes_cluster.aks ]
}

# Create the 'todo' namespace in Kubernetes
resource "kubernetes_namespace" "todo" {
  metadata {
    name = "todo"
  }
  depends_on = [ azurerm_kubernetes_cluster.aks ]
}

resource "kubernetes_manifest" "secret_store" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1"
    "kind" = "SecretStore"
    "metadata" = {
        "name" = "azure-kv-store"
        "namespace" = kubernetes_namespace.todo.metadata[0].name
    }
    "spec" = {
        "provider" = {
            "azurekv" = {
                "identityId" = azurerm_kubernetes_cluster.aks.kubelet_identity[0].client_id
                "vaultUrl" = azurerm_key_vault.kv.vault_uri # "https://bdo-devops-sqlserver-kv.vault.azure.net/"
                "authType" = "ManagedIdentity"
            }
        }
    }
  }
  depends_on = [ helm_release.external_secret, kubernetes_namespace.todo ]
}