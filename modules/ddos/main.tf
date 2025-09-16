resource "azurerm_network_ddos_protection_plan" "plan" {
  name                = "${var.name_prefix}-ddos"
  location            = var.location
  resource_group_name = var.resource_group
}