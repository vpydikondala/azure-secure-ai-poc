
resource "random_string" "s" {
  length  = 4
  upper   = false
  special = false
}
resource "azurerm_cosmosdb_account" "cosmos" {
  name                = "${var.name_prefix}-cosmos-${random_string.s.result}"
  location            = var.location
  resource_group_name = var.resource_group
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"
  consistency_policy { consistency_level = "Session" }
  geo_location {
    location          = var.location
    failover_priority = 0
  }
  automatic_failover_enabled = false
  analytical_storage_enabled = false
  capabilities { name = "EnableServerless" }
  free_tier_enabled = true
  tags              = var.tags
  depends_on = [
    var.depends_on_network,
    var.depends_on_rg,
    var.depends_on_dns
  ]

}
resource "azurerm_cosmosdb_sql_database" "db" {
  name                = "appdb"
  resource_group_name = var.resource_group
  account_name        = azurerm_cosmosdb_account.cosmos.name
}
resource "azurerm_cosmosdb_sql_container" "items" {
  name                = "items"
  resource_group_name = var.resource_group
  account_name        = azurerm_cosmosdb_account.cosmos.name
  database_name       = azurerm_cosmosdb_sql_database.db.name
  partition_key_paths = ["/pk"]
}
resource "azurerm_private_endpoint" "pep" {
  name                = "${var.name_prefix}-pep-cosmos"
  location            = var.location
  resource_group_name = var.resource_group
  subnet_id           = var.pe_subnet_id
  private_service_connection {
    name                           = "cosmos-connection"
    private_connection_resource_id = azurerm_cosmosdb_account.cosmos.id
    subresource_names              = ["Sql"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "cosmos-dns"
    private_dns_zone_ids = [var.private_dns_id]
  }
  tags = var.tags
}
