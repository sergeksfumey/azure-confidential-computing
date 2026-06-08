variable "resource_group_name" {
  description = "Resource group name"
  type        = string
  default     = "rg-confidential-computing-prod"
}

variable "location" {
  description = "Azure region — must support DCasv5/ECasv5 for AMD SEV-SNP"
  type        = string
  default     = "westeurope"
}

variable "key_vault_name" {
  description = "Key Vault name (globally unique)"
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  type        = string
}

variable "admin_username" {
  description = "VM admin username"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key"
  type        = string
  sensitive   = true
}

variable "nic_id" {
  description = "Network interface ID for the confidential VM"
  type        = string
}
