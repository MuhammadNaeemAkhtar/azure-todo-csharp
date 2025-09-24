
resource "azurerm_application_insights" "web" {
  name                = "${var.prefix}-appinsights"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  application_type    = "web"
  internet_ingestion_enabled = true
  internet_query_enabled     = false
  lifecycle {
    ignore_changes = [
      workspace_id
    ]
  }
}

resource "azurerm_key_vault_secret" "applicationinsights-connectionstring" {
  name         = "applicationinsights-connectionstring"
  value        = azurerm_application_insights.web.connection_string
  key_vault_id = azurerm_key_vault.kv.id
}