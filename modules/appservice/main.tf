
resource "azurerm_log_analytics_workspace" "law" {
  name                = "${var.name_prefix}-law"
  location            = var.location
  resource_group_name = var.resource_group
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}
resource "azurerm_application_insights" "appi" {
  name                = "${var.name_prefix}-appi"
  location            = var.location
  resource_group_name = var.resource_group
  workspace_id        = azurerm_log_analytics_workspace.law.id
  application_type    = "web"
  tags                = var.tags
}
resource "azurerm_service_plan" "asp" {
  name                = "${var.name_prefix}-asp"
  resource_group_name = var.resource_group
  location            = var.location
  os_type             = "Linux"
  sku_name            = "B1"
  tags                = var.tags
}
resource "azurerm_linux_web_app" "app" {
  name                = "${var.name_prefix}-web"
  resource_group_name = var.resource_group
  location            = var.location
  service_plan_id     = azurerm_service_plan.asp.id
  site_config {
    application_stack { node_version = "20-lts" }
    always_on              = true
    vnet_route_all_enabled = true
  }
  identity { type = "SystemAssigned" }
  app_settings = {
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.appi.connection_string
  }
  tags = var.tags
}
resource "azurerm_app_service_virtual_network_swift_connection" "vnetint" {
  app_service_id = azurerm_linux_web_app.app.id
  subnet_id      = var.appsvc_subnet_id
}
resource "azurerm_private_endpoint" "pep_web" {
  name                = "${var.name_prefix}-pep-web"
  location            = var.location
  resource_group_name = var.resource_group
  subnet_id           = var.pe_subnet_id
  private_service_connection {
    name                           = "web-connection"
    private_connection_resource_id = azurerm_linux_web_app.app.id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "web-dns"
    private_dns_zone_ids = [var.private_dns_web]
  }
  tags = var.tags
}
data "azurerm_client_config" "me" {}
resource "azurerm_key_vault_access_policy" "app_msi" {
  key_vault_id       = var.kv_id
  tenant_id          = azurerm_linux_web_app.app.identity[0].tenant_id
  object_id          = azurerm_linux_web_app.app.identity[0].principal_id
  secret_permissions = ["Get", "List"]
}
