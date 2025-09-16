
resource "azurerm_user_assigned_identity" "uami" {
  name                = "${var.name_prefix}-agent-uami"
  location            = var.location
  resource_group_name = var.resource_group
  tags                = var.tags
}
