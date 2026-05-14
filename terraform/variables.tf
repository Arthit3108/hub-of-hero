variable "tags" {
  description = "Tags to apply to all resource"
  type        = map(string)
  default     = {}
}

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "client_id" {
  description = "Existing Azure AD application (service principal app) client ID for GitHub OIDC"
  type        = string
}

variable "service_principal_object_id" {
  description = "Object ID of the existing Azure AD service principal used by GitHub Actions"
  type        = string
}

variable "manage_github_oidc_credential" {
  description = "Whether Terraform should manage the GitHub OIDC federated credential via AzureAD/Graph"
  type        = bool
  default     = false
}

variable "application_object_id" {
  description = "Object ID of the existing Azure AD application (required when manage_github_oidc_credential is true)"
  type        = string
  default     = ""
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "southeastasia"
}

variable "environment" {
  description = "The environment name (dev, uat, prod)"
  type        = string
  default     = "uat"

  validation {
    condition     = contains(["dev", "uat", "prod"], var.environment)
    error_message = "Environment must be one of: dev, uat, prod"
  }
}

# resource group 
variable "resource_group_name" {
  description = "Azure resource group name"
  type        = string
  default     = "hero-hub"
}

# Network
variable "vnet_name" {
  description = "Azure virtual network name"
  type        = string
  default     = "vnet-main"
}


variable "vnet_address_space" {
  description = "Azure virtual network address space"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_address_prefixes" {
  description = "Azure subnet address prefixes"
  type        = string
  default     = "10.0.0.0/24"
}

variable "vm_name" {
  description = "Vm Instance name"
  type        = string
  default     = "vm-main"
}

variable "vm_size" {
  description = "Vm Size"
  type        = string
  default     = "Standard_B2ts_v2"
}

variable "admin_username" {
  description = "Admin username"
  type        = string
  default     = "azureadmin"
}

variable "disk_size_gb" {
  description = "size of os disk in gb"
  type        = number
  default     = 30
}

variable "allow_ssh_cidrs" {
  description = "list of cidr blocks to allow ssh access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "admin_ssh_keys" {
  description = "List of public SSH keys (strings) for all team members including the creator"
  type        = list(string)
  default     = []
}

variable "team_members" {
  description = "List of team member emails to grant access"
  type        = list(string)
}

variable "github_oidc_subject" {
  description = "GitHub OIDC subject claim allowed for this repo/workflow"
  type        = string
  default     = "repo:Chayut13/hub-of-heroes:ref:refs/heads/main"
}
