
# Create a public IP for the Firewall
resource "azurerm_public_ip" "afw_pip" {
  name                = "${var.name_prefix}-afw-pip"
  location            = var.location
  resource_group_name = var.resource_group
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}
resource "azurerm_firewall" "afw" {
  name                = "${var.name_prefix}-afw"
  location            = var.location
  resource_group_name = var.resource_group
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"
  ip_configuration {
    name                 = "ipconfig"
    subnet_id            = var.firewall_subnet
    public_ip_address_id = azurerm_public_ip.afw_pip.id

  }
  depends_on = [var.depends_on_network]
  tags       = var.tags
}
resource "azurerm_firewall_network_rule_collection" "allow" {
  name                = "AllowHTTPs"
  azure_firewall_name = azurerm_firewall.afw.name
  resource_group_name = var.resource_group
  priority            = 100
  action              = "Allow"
  rule {
    name                  = "egress-web"
    source_addresses      = ["0.0.0.0/0"]
    destination_addresses = ["*"]
    destination_ports     = ["80", "443"]
    protocols             = ["TCP"]
  }
}
resource "azurerm_route_table" "rt" {
  name                = "${var.name_prefix}-rt-egress"
  resource_group_name = var.resource_group
  location            = var.location
  route {
    name                   = "default"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.afw.ip_configuration[0].private_ip_address
  }
  tags = var.tags
}
resource "azurerm_subnet_route_table_association" "assoc" {
  for_each       = { for i, id in var.route_subnet_ids : i => id }
  subnet_id      = each.value
  route_table_id = azurerm_route_table.rt.id
}
