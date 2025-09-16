
resource "azurerm_virtual_network" "vnet" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group
  address_space       = var.address_space
  tags                = var.tags

  dynamic "ddos_protection_plan" {
    for_each = var.ddos_protection_plan_id == null ? [] : [var.ddos_protection_plan_id]
    content {
      id     = ddos_protection_plan.value
      enable = true
    }
  }


}
locals {
  delegations = {
    appsvc_int = {
      name = "Microsoft.Web/serverFarms"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action",
        "Microsoft.Network/virtualNetworks/subnets/unprepareNetworkPolicies/action",
      ]
    }
  }
}
resource "azurerm_subnet" "subnets" {
  for_each = var.subnets

  # Special-case names for Bastion & Firewall; default to "snet-<key>" for others
  name = (
    each.key == "bastion" ? "AzureBastionSubnet" :
    each.key == "firewall" ? "AzureFirewallSubnet" :
    "snet-${each.key}"
  )

  resource_group_name  = var.resource_group
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [each.value]

  # Needed for Azure Cognitive Services (OpenAI) VNet ACL on ai_agent_int
  service_endpoints = each.key == "ai_agent_int" ? ["Microsoft.CognitiveServices"] : []

  # Disable PE policies only on the private endpoint subnet
  private_endpoint_network_policies = each.key == "private_ep" ? "Disabled" : "Enabled"

  # Delegate App Service integration subnet
  dynamic "delegation" {
    for_each = each.key == "appsvc_int" ? [1] : []
    content {
      name = "appsvcdelegation"
      service_delegation {
        name    = local.delegations.appsvc_int.name
        actions = local.delegations.appsvc_int.actions
      }
    }
  }
  depends_on = [azurerm_virtual_network.vnet]
}

