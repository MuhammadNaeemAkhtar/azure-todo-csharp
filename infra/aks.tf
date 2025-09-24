# AKS Cluster (Free Tier friendly: 1 node, free SKU, system node pool)
resource "azurerm_kubernetes_cluster" "aks" {
  name                = "${var.prefix}-aks-cluster-01"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = "${var.prefix}-aks"

  default_node_pool {
    name       = "${replace(var.prefix, "-", "")}np"
    node_count = var.aks_node_count
    vm_size    = var.aks_node_vm_size
    # os_disk_size_gb = 30
    upgrade_settings {
      drain_timeout_in_minutes      = 0
      max_surge                     = "10%"
      node_soak_duration_in_minutes = 0
    }
  }

  identity {
    type = "SystemAssigned"
  }

  sku_tier = "Free"
}

# Grant AKS managed identity permission to publish metrics to Application Insights
resource "azurerm_role_assignment" "aks_appinsights_metrics_publisher" {
  scope                = azurerm_application_insights.web.id
  role_definition_name = "Monitoring Metrics Publisher"
  principal_id         = azurerm_kubernetes_cluster.aks.identity[0].principal_id
}