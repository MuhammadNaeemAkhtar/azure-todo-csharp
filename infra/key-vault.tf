# ---------------------------
# Key Vault (to store SQL admin creds + connection string)
# ---------------------------
resource "azurerm_key_vault" "kv" {
  name                        = "${var.prefix}-sqlserver-kv"
  location                    = azurerm_resource_group.rg.location
  resource_group_name         = azurerm_resource_group.rg.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"

  # For real environments you should enable purge protection.
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false
}

#--------------------------------
# granting permisions to aks
# ---------------------------
resource "azurerm_key_vault_access_policy" "aks" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id

  secret_permissions = ["Get", "List"]
}

# Allow Terraform's own principal (the one running terraform apply) to manage secrets
resource "azurerm_key_vault_access_policy" "terraform_policy" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = [
    "Get",
    "List",
    "Set",
    "Delete",
    "Purge",
    "Recover"
  ]
}

# ---------------------------
# SQL Admin username/password (stored in KV)
# ---------------------------
resource "random_password" "sql_admin_password" {
  length           = 24
  special          = true
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
  override_special = "!@#$%^&*-_=+"
}

resource "azurerm_key_vault_secret" "kv_sql_admin_pass" {
  name         = "sql-admin-password"
  value        = random_password.sql_admin_password.result
  key_vault_id = azurerm_key_vault.kv.id
}

resource "azurerm_role_assignment" "aks_kv_role" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}

# ---------------------------
# Store a connection string in Key Vault too
# ---------------------------
locals {
  ado_net_conn_string = "Server=mssql,1433;Database=master;Persist Security Info=False;User ID=sa;Password=${random_password.sql_admin_password.result};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=True;Connection Timeout=30;"
}

resource "azurerm_key_vault_secret" "kv_sql_connstr" {
  name         = "SqlConnectionString"
  value        = local.ado_net_conn_string
  key_vault_id = azurerm_key_vault.kv.id
}