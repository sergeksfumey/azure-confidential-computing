# =============================================================================
# Environment: Production
# Description: Azure Confidential Computing for Financial Workloads
# =============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate-prod"
    storage_account_name = "stgtfstateprod001"
    container_name       = "tfstate"
    key                  = "confidential-computing/prod.tfstate"
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }
}

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

module "networking" {
  source              = "../../modules/networking"
  vnet_name           = "vnet-confidential-prod"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  key_vault_id        = module.key_vault.key_vault_id
  tags                = local.tags
}

module "key_vault" {
  source                     = "../../modules/key-vault"
  key_vault_name             = var.key_vault_name
  resource_group_name        = azurerm_resource_group.main.name
  location                   = var.location
  sku_name                   = "premium"
  allowed_subnet_ids         = [module.networking.confidential_subnet_id]
  log_analytics_workspace_id = var.log_analytics_workspace_id
  tags                       = local.tags
}

module "confidential_vm" {
  source              = "../../modules/confidential-vm"
  vm_name             = "vm-confidential-prod-001"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  vm_size             = "Standard_DC2as_v5"
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  nic_id              = var.nic_id
  key_vault_id        = module.key_vault.key_vault_id
  tags                = local.tags
}

locals {
  tags = {
    environment = "prod"
    project     = "confidential-computing"
    compliance  = "pci-dss-gdpr-iso27001"
    owner       = "infrastructure-team"
  }
}
