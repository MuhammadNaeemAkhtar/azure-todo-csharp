resource "azurerm_resource_group" "rg" {
  name     = "${var.prefix}-rg-01"
  location = var.location
}

resource "azurerm_public_ip" "aks_ingress_ip" {
  name                = "aks-ingress-ip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}