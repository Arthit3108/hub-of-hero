
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}


locals {
  common_tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "terraform"
  })
}

# Keep ACR name globally unique within Azure.
resource "random_id" "acr_suffix" {
  byte_length = 3
}

# resource group 
resource "azurerm_resource_group" "main" {
  name     = "${var.resource_group_name}-${var.environment}"
  location = var.location
  tags     = local.common_tags
}

# virtual network
resource "azurerm_virtual_network" "main" {
  name                = "${var.vnet_name}-${var.environment}"
  address_space       = [var.vnet_address_space]
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags
}

# subnet 
resource "azurerm_subnet" "main" {
  name                 = "${var.vnet_name}-subnet-${var.environment}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.subnet_address_prefixes]
}

# Network security group 
resource "azurerm_network_security_group" "main" {
  name                = "${var.vnet_name}-nsg-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags

  # Allow SSH (port22)
  security_rule {
    name                       = "AllowSSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefixes    = var.allow_ssh_cidrs
    destination_address_prefix = "*"
  }

  # Allow HTTP (port80)
  security_rule {
    name                       = "AllowHTTP"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow HTTPS (port 443)
  security_rule {
    name                       = "AllowHTTPS"
    priority                   = 300
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# connect network security group to subnet 
resource "azurerm_subnet_network_security_group_association" "main" {
  subnet_id                 = azurerm_subnet.main.id
  network_security_group_id = azurerm_network_security_group.main.id
}

# public ip address 
resource "azurerm_public_ip" "main" {
  name                = "${var.vnet_name}-pip-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}


# network interface 
resource "azurerm_network_interface" "main" {
  name                = "${var.vm_name}-nic-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.main.id
  }
}

resource "azurerm_container_registry" "main" {
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  name                = "acr${var.environment}${random_id.acr_suffix.hex}"
  sku                 = "Basic"

  tags = local.common_tags
}

# Vm instance 
resource "azurerm_linux_virtual_machine" "main" {
  name                = "${var.vm_name}-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  size                = var.vm_size
  admin_username      = var.admin_username
  tags                = local.common_tags

  network_interface_ids = [azurerm_network_interface.main.id]

  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = var.disk_size_gb
  }

  dynamic "admin_ssh_key" {
    for_each = var.admin_ssh_keys
    content {
      username   = var.admin_username
      public_key = admin_ssh_key.value
    }
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }


  disable_password_authentication = true

  # DESIGN JUSTIFICATION: Commented out custom_data to delegate software configuration 
  # and web server setup to Ansible, ensuring centralized configuration management.
  # custom_data = base64encode(<<-EOF
  #       #!/bin/bash
  #       set -e
  #       apt-get update -y
  #       apt-get install -y nginx
  #       systemctl enable nginx
  #       systemctl start nginx
  #       echo "<h1>Hello from ${var.vm_name} (${var.environment})</h1>" > /var/www/html/index.html
  #   EOF
  # )

}
