
resource "random_string" "s" {
  length  = 4
  upper   = false
  special = false
}
resource "azurerm_cognitive_account" "aoai" {
  name                  = "${var.name_prefix}-openai-${random_string.s.result}"
  location              = var.location
  resource_group_name   = var.resource_group
  kind                  = "OpenAI"
  sku_name              = "S0"
  custom_subdomain_name = "${var.name_prefix}-aoai-${random_string.s.result}"
  identity {
    type = "SystemAssigned"
  }
  network_acls {
    default_action = "Deny"
    virtual_network_rules { subnet_id = var.ai_agent_subnet_id }
  }
  tags = var.tags
  depends_on = [
    var.depends_on_network,
    var.depends_on_rg,
    var.depends_on_dns
  ]
}
resource "azurerm_private_endpoint" "pep" {
  name                = "${var.name_prefix}-pep-openai"
  location            = var.location
  resource_group_name = var.resource_group
  subnet_id           = var.pe_subnet_id
  private_service_connection {
    name                           = "openai-conn"
    private_connection_resource_id = azurerm_cognitive_account.aoai.id
    subresource_names              = ["account"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "openai-dns"
    private_dns_zone_ids = [var.private_dns_id]
  }
  tags = var.tags
}

