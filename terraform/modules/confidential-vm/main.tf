# =============================================================================
# Module: confidential-vm
# Description: Azure Confidential VM with AMD SEV-SNP and Trusted Launch
# VM Family: DCasv5 / ECasv5 series (AMD SEV-SNP required)
# =============================================================================

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

resource "azurerm_linux_virtual_machine" "confidential_vm" {
  name                = var.vm_name
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size
  admin_username      = var.admin_username

  network_interface_ids = [var.nic_id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"

    security_encryption_type = "VMGuestStateOnly"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-confidential-vm-jammy"
    sku       = "22_04-lts-cvm"
    version   = "latest"
  }

  vtpm_enabled        = true
  secure_boot_enabled = true

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

# Key Vault access policy for Managed Identity
resource "azurerm_key_vault_access_policy" "vm_identity" {
  key_vault_id = var.key_vault_id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_linux_virtual_machine.confidential_vm.identity[0].principal_id

  key_permissions = [
    "Get",
    "Sign",
    "Verify"
  ]
}

data "azurerm_client_config" "current" {}

output "vm_id" {
  value = azurerm_linux_virtual_machine.confidential_vm.id
}

output "vm_principal_id" {
  value = azurerm_linux_virtual_machine.confidential_vm.identity[0].principal_id
}
