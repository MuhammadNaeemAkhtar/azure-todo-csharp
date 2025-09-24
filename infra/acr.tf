# ACR
# api app container registry
resource "azurerm_container_registry" "todo_api" {
  name                = "${replace(var.prefix, "-", "")}todoapi"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = true
}

# API app ACR pull role assignment from AKS
resource "azurerm_role_assignment" "todo_api_acr_pull" {
  scope                = azurerm_container_registry.todo_api.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}

# web app container registry
resource "azurerm_container_registry" "todo_web" {
  name                = "${replace(var.prefix, "-", "")}todoweb"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = true
}

# API app ACR pull role assignment from AKS
resource "azurerm_role_assignment" "todo_web_acr_pull" {
  scope                = azurerm_container_registry.todo_web.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}