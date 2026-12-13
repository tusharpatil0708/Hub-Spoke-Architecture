
# ---------------------------------------------------
# Linux Virtual Machine Scale Set
# ---------------------------------------------------

resource "azurerm_linux_virtual_machine_scale_set" "vmss" {
  name                = var.vmss_name
  resource_group_name = var.resource_group_name
  location            = var.location

  sku       = var.vm_size
  instances = var.instance_count

  computer_name_prefix = var.vmss_name

  admin_username                  = var.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  upgrade_mode                    = "Automatic"
  overprovision                   = false

  single_placement_group = false

  # ---------------------------------------------------
  # Operating System Image
  # ---------------------------------------------------

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # ---------------------------------------------------
  # OS Disk
  # ---------------------------------------------------

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  # ---------------------------------------------------
  # Network Interface
  # ---------------------------------------------------

  network_interface {
    name    = "${var.vmss_name}-nic"
    primary = true

    ip_configuration {
      name      = "${var.vmss_name}-ipconfig"
      primary   = true
      subnet_id = var.subnet_id
      version   = "IPv4"

      load_balancer_backend_address_pool_ids       = var.load_balancer_backend_address_pool_ids
      application_gateway_backend_address_pool_ids = var.application_gateway_backend_address_pool_ids
    }
  }

  # ---------------------------------------------------
  # System Assigned Managed Identity
  # ---------------------------------------------------

  identity {
    type = "SystemAssigned"
  }

  lifecycle {
    ignore_changes = [
      instances
    ]
  }

  # ---------------------------------------------------
  # Boot Diagnostics
  # ---------------------------------------------------

  boot_diagnostics {}

  tags = var.tags
}
