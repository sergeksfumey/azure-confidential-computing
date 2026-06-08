variable "vm_name" {
  description = "Name of the confidential virtual machine"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure region — must support AMD SEV-SNP (DCasv5/ECasv5)"
  type        = string
}

variable "vm_size" {
  description = "VM size — must be DCasv5 or ECasv5 series for AMD SEV-SNP"
  type        = string
  default     = "Standard_DC2as_v5"
}

variable "admin_username" {
  description = "VM administrator username"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
  sensitive   = true
}

variable "nic_id" {
  description = "Network interface ID"
  type        = string
}

variable "key_vault_id" {
  description = "Key Vault ID for Managed Identity access policy"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
