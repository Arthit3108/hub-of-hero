
# Define the list of users to grant access
variable "team_members" {
  description = "List of team member emails to grant access"
  type        = list(string)
  default     = [
    "kanlayaphat.prak@kmutt.ac.th",
    "korawit.srit@kmutt.ac.th",
    "jirattichai.want@kmutt.ac.th"
  ]
}

# 1. Look up existing users in the KMUTT directory
data "azuread_user" "members" {
  for_each            = toset(var.team_members)
  user_principal_name = each.value
}

# 2. Assign Contributor role to the Resource Group for each user
resource "azurerm_role_assignment" "resource_group_contributor" {
  for_each             = data.azuread_user.members
  scope                = azurerm_resource_group.main.id
  role_definition_name = "Contributor"
  principal_id         = each.value.object_id

  depends_on = [azurerm_resource_group.main]
}

# Output the assigned users' names for confirmation
output "assigned_users" {
  value = [for u in data.azuread_user.members : "Assigned: ${u.display_name}"]
}
