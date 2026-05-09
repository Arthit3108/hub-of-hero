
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
