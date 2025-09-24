output "key_vault_uri" {
  value = azurerm_key_vault.kv.vault_uri
}

output "aks_public_ip" {
  value = azurerm_public_ip.aks_ingress_ip.ip_address
}