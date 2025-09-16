resource "azurerm_linux_virtual_machine_scale_set" "vmss" {
  name                            = "${var.name_prefix}-agents"
  resource_group_name             = var.resource_group
  location                        = var.location
  sku                             = "Standard_B2s"
  instances                       = var.instances
  admin_username                  = "azureuser"
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  network_interface {
    name    = "nic"
    primary = true

    ip_configuration {
      name      = "ipconfig"
      primary   = true
      subnet_id = var.subnet_id
      # No private_ip_address_allocation in VMSS; dynamic by default
    }
  }

  tags = var.tags
}
