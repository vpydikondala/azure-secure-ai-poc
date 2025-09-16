locals {
  accounts_api = "2025-06-01" # Microsoft.CognitiveServices/accounts
  proj_api     = "2025-06-01" # Microsoft.CognitiveServices/accounts/projects
  conns_api    = "2025-06-01" # Microsoft.CognitiveServices/accounts/projects/connections
}

resource "random_string" "s" {
  length  = 4
  upper   = false
  special = false
}

# 1) Azure AI Foundry ACCOUNT (parent) — single definition
resource "azapi_resource" "foundry" {
  type      = "Microsoft.CognitiveServices/accounts@${local.accounts_api}"
  name      = "${var.name_prefix}-aif-${random_string.s.result}"
  parent_id = var.resource_group_id
  location  = var.location

  # ensure API accepts our payload even if schema drifts
  schema_validation_enabled = false
  # required for project creation
  identity { type = "SystemAssigned" }

  body = {
    kind = "AIServices"
    sku  = { name = "S0" }
    properties = {
      publicNetworkAccess    = "Enabled" # can be set to "Disabled" later
      disableLocalAuth       = false
      allowProjectManagement = true
      customSubDomainName    = "${var.name_prefix}-aif-${random_string.s.result}"
    }
  }
  depends_on = [
    var.depends_on_cosmos,
    var.depends_on_search,
    var.depends_on_storage
  ]
  tags = var.tags
}

# 2) Private Endpoint for the Foundry account
resource "azurerm_private_endpoint" "pep_foundry" {
  name                = "${var.name_prefix}-pep-foundry"
  location            = var.location
  resource_group_name = var.resource_group
  subnet_id           = var.pe_subnet_id

  private_service_connection {
    name                           = "foundry-conn"
    private_connection_resource_id = azapi_resource.foundry.id
    subresource_names              = ["account"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "foundry-dns"
    private_dns_zone_ids = [var.private_dns_id]
  }

  tags = var.tags
}

# 3) PROJECT (optional, gated)
resource "azapi_resource" "project" {
  count     = var.create_project ? 1 : 0
  type      = "Microsoft.CognitiveServices/accounts/projects@${local.proj_api}"
  name      = "${var.name_prefix}-proj"
  parent_id = azapi_resource.foundry.id
  location  = var.location
  # schema_validation_enabled = false

  body = {
    properties = {
      description = "PoC project"
    }
  }

  tags = var.tags
}

# 4) CONNECTIONS (optional; only when project is created)
resource "azapi_resource" "conn_storage" {
  count                     = var.create_project ? 1 : 0
  type                      = "Microsoft.CognitiveServices/accounts/projects/connections@${local.conns_api}"
  name                      = "storage-default"
  parent_id                 = azapi_resource.project[0].id
  schema_validation_enabled = false

  body = {
    properties = {
      kind     = "AzureBlobStorage"
      target   = var.storage_account_id # ARM ID string
      authType = "ManagedIdentity"
      metadata = { defaultContainer = "agent-data" }
    }
  }
}

resource "azapi_resource" "conn_search" {
  count                     = var.create_project ? 1 : 0
  type                      = "Microsoft.CognitiveServices/accounts/projects/connections@${local.conns_api}"
  name                      = "search-default"
  parent_id                 = azapi_resource.project[0].id
  schema_validation_enabled = false

  body = {
    properties = {
      kind     = "AzureCognitiveSearch"
      target   = var.search_service_id # ARM ID string
      authType = "ManagedIdentity"
    }
  }
}

resource "azapi_resource" "conn_cosmos" {
  count                     = var.create_project ? 1 : 0
  type                      = "Microsoft.CognitiveServices/accounts/projects/connections@${local.conns_api}"
  name                      = "cosmos-default"
  parent_id                 = azapi_resource.project[0].id
  schema_validation_enabled = false

  body = {
    properties = {
      kind     = "AzureCosmosDB"
      target   = var.cosmos_account_id # ARM ID string
      authType = "ManagedIdentity"
      metadata = { database = "appdb", container = "items" }
    }
  }
}
