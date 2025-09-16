
output "zone_ids" {
  value = {
    kv     = azurerm_private_dns_zone.z["kv"].id
    blob   = azurerm_private_dns_zone.z["blob"].id
    web    = azurerm_private_dns_zone.z["web"].id
    search = azurerm_private_dns_zone.z["search"].id
    cosmos = azurerm_private_dns_zone.z["cosmos"].id
    openai = azurerm_private_dns_zone.z["openai"].id
  }
}
