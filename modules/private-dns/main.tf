
locals {
  zones = {
    kv     = "privatelink.vaultcore.azure.net"
    blob   = "privatelink.blob.core.windows.net"
    web    = "privatelink.azurewebsites.net"
    search = "privatelink.search.windows.net"
    cosmos = "privatelink.documents.azure.com"
    openai = "privatelink.openai.azure.com"
  }
}
resource "azurerm_private_dns_zone" "z" {
  for_each            = local.zones
  name                = each.value
  resource_group_name = var.resource_group
  tags                = var.tags
}
resource "azurerm_private_dns_zone_virtual_network_link" "lnk" {
  for_each              = azurerm_private_dns_zone.z
  name                  = "lnk-${each.key}"
  resource_group_name   = var.resource_group
  private_dns_zone_name = each.value.name
  virtual_network_id    = var.vnet_id
}
