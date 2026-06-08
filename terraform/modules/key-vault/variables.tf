variable "key_vault_name" {
  description = "Key Vault name (globally unique)"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "sku_name" {
  description = "Key Vault SKU: standard or premium (premium for dedicated HSM backing)"
  type        = string
  default     = "premium"
}

variable "allowed_subnet_ids" {
  description = "Subnet IDs allowed to access Key Vault"
  type        = list(string)
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for audit logging"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
