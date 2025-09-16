
resource "random_string" "s" {
  length  = 6
  upper   = false
  special = false
}
resource "azurerm_storage_account" "sa" {
  name                            = replace("${var.name_prefix}sa${random_string.s.result}", "-", "")
  resource_group_name             = var.resource_group
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  depends_on = [
    var.depends_on_network,
    var.depends_on_rg,
    var.depends_on_dns
  ]
  tags = var.tags
}
# Private endpoint for blob (knowledge store)
resource "azurerm_private_endpoint" "pep_blob" {
  name                = "${var.name_prefix}-pep-blob"
  location            = var.location
  resource_group_name = var.resource_group
  subnet_id           = var.pe_subnet_id

  private_service_connection {
    name                           = "blob-conn"
    private_connection_resource_id = azurerm_storage_account.sa.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "blob-dns"
    private_dns_zone_ids = [var.private_dns_blob_zone_id]
  }

  tags = var.tags
}

