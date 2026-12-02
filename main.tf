#resource group creation
resource "azurerm_resource_group" "RG-11" {
    name = var.rg_name
    location = var.loc-name 
}

#vnet creation
resource "azurerm_virtual_network" "RG-11" {
  name = var.vnet-name
  address_space = var.ipaddress
  resource_group_name = azurerm_resource_group.RG-11.name
  location = azurerm_resource_group.RG-11.location
}

#subnet creation
resource "azurerm_subnet" "subnet-11" {
  name = var.subnet-name
  address_prefixes = var.subnet-ip
  resource_group_name = azurerm_resource_group.RG-11.name
  virtual_network_name = azurerm_virtual_network.RG-11.name
}

#PIP
resource "azurerm_public_ip" "example" {
  name                = var.pip-name
  resource_group_name = azurerm_resource_group.RG-11.name
  location            = azurerm_resource_group.RG-11.location
  allocation_method   = "Static"

  tags = {
    environment = "Production"
  }
}

#NIC card creation and attaching to pip
resource "azurerm_network_interface" "example" {
  name                = var.NIC-name
  location            = azurerm_resource_group.RG-11.location
  resource_group_name = azurerm_resource_group.RG-11.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet-11.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.example.id
  }
}

#NSG creation and subnet association
resource "azurerm_network_security_group" "example" {
  name                = var.nsg-name
  location            = azurerm_resource_group.RG-11.location
  resource_group_name = azurerm_resource_group.RG-11.name

  security_rule {
    name                       = "test123"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "example" {
  subnet_id                 = azurerm_subnet.subnet-11.id
  network_security_group_id = azurerm_network_security_group.example.id
}

#Linux VM creation
resource "azurerm_linux_virtual_machine" "my_terraform_vm" {
  name                  = "Bharath-VM777"
  location              = azurerm_resource_group.RG-11.location
  resource_group_name   = azurerm_resource_group.RG-11.name
  network_interface_ids = [azurerm_network_interface.example.id]
  size                  = "Standard_D4ds_v7"

  os_disk {
    name                 = "myOsDisk"
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  computer_name  = "vm-777"
  admin_username = "azadmin"
  disable_password_authentication = false 
  admin_password = "Bharath@12345"

}