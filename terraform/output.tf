output "resource_group_name" {
  description = "Resource group name"
  value       = azurerm_resource_group.main.name
}

output "vm_name" {
  description = "ชื่อ VM Instance"
  value       = azurerm_linux_virtual_machine.main.name
}

output "vm_public_ip" {
  description = "Public IP ที่ใช้เข้าถึง VM"
  value       = azurerm_public_ip.main.ip_address
}

output "vm_private_ip" {
  description = "Private IP ของ VM"
  value       = azurerm_network_interface.main.private_ip_address
}

output "vnet_name" {
  description = "ชื่อ Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "web_url" {
  description = "URL สำหรับเข้าเว็บไซต์"
  value       = "http://${azurerm_public_ip.main.ip_address}"
}

output "ssh_command" {
  description = "คำสั่ง SSH เข้า VM"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.main.ip_address}"
}

output "acr_login_server" {
  description = "ACR Login Server URL"
  value       = azurerm_container_registry.main.login_server
}

output "acr_name" {
  description = "ACR Name"
  value       = azurerm_container_registry.main.name
}