
# 1. Assign Contributor role to the Resource Group for each user using their Object IDs directly
# This bypasses the need for "User.Read.All" directory permissions
resource "azurerm_role_assignment" "resource_group_contributor" {
  for_each             = toset(var.team_members)
  scope                = azurerm_resource_group.main.id
  role_definition_name = "Contributor"
  principal_id         = each.value

  depends_on = [azurerm_resource_group.main]
}

# Output the assigned IDs for confirmation
output "assigned_user_ids" {
  value = var.team_members
}

# 2. Optionally manage GitHub OIDC trust via Graph.
# resource "azuread_application_federated_identity_credential" "github_oidc" {
#   count          = var.manage_github_oidc_credential ? 1 : 0
#   application_id = var.application_object_id
#   display_name   = "github-main-branch-oidc"
#   description    = "GitHub Actions OIDC trust for main branch"
#   audiences      = ["api://AzureADTokenExchange"]
#   issuer         = "https://token.actions.githubusercontent.com"

#   subject = var.github_oidc_subject
# }

# # 3. Assign the "AcrPush" role to the ACR
# resource "azurerm_role_assignment" "acr_push" {
#   scope                            = azurerm_container_registry.main.id
#   role_definition_name             = "AcrPush"
#   principal_id                     = var.service_principal_object_id
#   skip_service_principal_aad_check = true
# }

# output "github_actions_principal_id" {
#   description = "Service principal object ID used for ACR role assignment"
#   value       = var.service_principal_object_id
# }

# output "github_oidc_subject" {
#   description = "Configured subject claim trusted for GitHub OIDC"
#   value       = var.github_oidc_subject
# }

# NOTE:
# The current CI/CD deploy flow authenticates Docker pulls on the VM using a short-lived
# ACR access token obtained by GitHub Actions (Azure OIDC + `az acr login --expose-token`).
# Therefore, VM-managed-identity AcrPull assignment is not required in this module.
