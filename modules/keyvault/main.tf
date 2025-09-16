
data "azurerm_client_config" "me" {}
resource "random_string" "suf" {
  length  = 4
  upper   = false
  special = false
}
resource "azurerm_key_vault" "kv" {
  name                       = "${var.name_prefix}kv${random_string.suf.result}"
  location                   = var.location
  resource_group_name        = var.resource_group
  tenant_id                  = data.azurerm_client_config.me.tenant_id
  sku_name                   = "standard"
  purge_protection_enabled   = true
  soft_delete_retention_days = 7
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
  tags = var.tags
}
