
resource "random_string" "s" {
  length  = 4
  upper   = false
  special = false
}
resource "azurerm_search_service" "search" {
  name                = "${var.name_prefix}-search-${random_string.s.result}"
  resource_group_name = var.resource_group
  location            = var.location

  sku             = "basic" # <- was "free"
  replica_count   = 1       # basic: min 1
  partition_count = 1       # basic: 1
  depends_on = [
    var.depends_on_network,
    var.depends_on_rg,
    var.depends_on_dns
  ]
  # keep your other settings (auth options, IP rules, etc.) as they were
  tags = var.tags
}

resource "azurerm_private_endpoint" "pep" {
  name                = "${var.name_prefix}-pep-search"
  location            = var.location
  resource_group_name = var.resource_group
  subnet_id           = var.pe_subnet_id
  private_service_connection {
    name                           = "search-connection"
    private_connection_resource_id = azurerm_search_service.search.id
    subresource_names              = ["searchService"]
    is_manual_connection           = false
  }
  private_dns_zone_group {
    name                 = "search-dns"
    private_dns_zone_ids = [var.private_dns_id]
  }
  tags = var.tags
}
