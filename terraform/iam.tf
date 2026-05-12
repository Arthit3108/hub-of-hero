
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

# 1. Reuse existing App Registration by client ID
data "azuread_application" "github_actions" {
  client_id = var.client_id
}

# Ensure a service principal exists in this tenant for the app.
resource "azuread_service_principal" "github_actions_sp" {
  client_id    = data.azuread_application.github_actions.client_id
  use_existing = true
}

# 2. Establish OIDC Trust (No passwords needed)
resource "azuread_application_federated_identity_credential" "github_oidc" {
  application_id = data.azuread_application.github_actions.id
  display_name   = "github-main-branch-oidc"
  description    = "GitHub Actions OIDC trust for main branch"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"

  subject = var.github_oidc_subject
}

# 3. Assign the "AcrPush" role to the ACR
resource "azurerm_role_assignment" "acr_push" {
  scope                            = azurerm_container_registry.main.id
  role_definition_name             = "AcrPush"
  principal_id                     = azuread_service_principal.github_actions_sp.object_id
  skip_service_principal_aad_check = true
}

output "github_actions_principal_id" {
  description = "Service principal object ID used for ACR role assignment"
  value       = azuread_service_principal.github_actions_sp.object_id
}

output "github_oidc_subject" {
  description = "Configured subject claim trusted for GitHub OIDC"
  value       = var.github_oidc_subject
}
