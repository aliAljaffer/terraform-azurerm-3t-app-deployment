resource "azurerm_linux_virtual_machine_scale_set" "vmss_backend" {
  name                = "vmss-backend"
  resource_group_name = var.rg_name
  location            = var.rg_location
  admin_username      = "ali"
  admin_password      = var.admin_pswd
  instances           = local.num_instances
  sku                 = "Standard_B2ls_v2"

  computer_name_prefix = "backend"
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadOnly"
    storage_account_type = "Standard_LRS"
  }

  admin_ssh_key {
    public_key = file("~/.ssh/id_rsa.pub")
    username   = "ali"
  }

  custom_data = base64encode(templatefile("${path.module}/custom_data/cloud-init-backend.yml", {
    vault_name       = var.kvault_name
    database_url     = var.DB_HOST
    registry_name    = var.registry_name
    tier             = "backend"
    not_sure_yet     = var.backend_url
    ansible_repo_url = var.ansible_repo_url
    DB_PORT          = var.DB_PORT
  }))

  network_interface {
    name    = "vmss-be-nic"
    primary = true
    ip_configuration {
      name = "#TODO"
      application_gateway_backend_address_pool_ids = [ #TODO
      ]
      primary   = true
      subnet_id = var.subnet_ids["backend_subnet"]
    }
  }

  identity {
    type = "SystemAssigned"
  }
}
resource "azurerm_linux_virtual_machine_scale_set" "vmss_frontend" {
  name                 = "vmss-frontend"
  resource_group_name  = var.rg_name
  location             = var.rg_location
  admin_username       = "ali"
  admin_password       = var.admin_pswd
  instances            = local.num_instances
  sku                  = "Standard_B2ls_v2"
  computer_name_prefix = "frontend"

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
  admin_ssh_key {
    public_key = file("~/.ssh/id_rsa.pub")
    username   = "ali"
  }

  os_disk {
    caching              = "ReadOnly"
    storage_account_type = "Standard_LRS"
  }
  custom_data = base64encode(templatefile("${path.module}/custom_data/cloud-init-frontend.yml", {
    registry_name    = var.registry_name
    tier             = "frontend"
    not_sure_yet     = var.backend_url
    ansible_repo_url = var.ansible_repo_url
  }))

  network_interface {
    name    = "vmss-fe-nic"
    primary = true
    ip_configuration {
      name = "#TODO"
      application_gateway_backend_address_pool_ids = [ #TODO
      ]
      primary   = true
      subnet_id = var.subnet_ids["frontend_subnet"]
    }
  }

  identity {
    type = "SystemAssigned"
  }
}

# BASTION

resource "azurerm_public_ip" "bastion_ip" {
  name                = "bastion-pip"
  location            = var.rg_location
  resource_group_name = var.rg_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_bastion_host" "bastion" {
  name                = "bastion-vm"
  location            = var.rg_location
  resource_group_name = var.rg_name
  virtual_network_id  = var.vnet_ids["main_vnet"]

  ip_configuration {
    name                 = "ip-config"
    subnet_id            = var.subnet_ids["AzureBastionSubnet"]
    public_ip_address_id = azurerm_public_ip.bastion_ip.id
  }
}

# SONARQUBE

resource "azurerm_linux_virtual_machine" "sq_vm" {
  name                = "${var.resource_prefix}-vm"
  location            = var.rg_location
  resource_group_name = var.rg_name
  size                = "Standard_D2s_v3"
  admin_username      = "ali"
  admin_password      = var.admin_pswd

  disable_password_authentication = false
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadOnly"
    storage_account_type = "Standard_LRS"
  }
  network_interface_ids = [azurerm_network_interface.sq_nic.id]

  custom_data = filebase64("${path.module}/custom_data/cloud-init-sonarqube.sh")
}

resource "azurerm_public_ip" "pip" {
  name                = "${var.resource_prefix}-main-pip"
  location            = var.rg_location
  resource_group_name = var.rg_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "sq_nic" {
  name                = "${var.resource_prefix}-nic"
  location            = var.rg_location
  resource_group_name = var.rg_name
  ip_configuration {
    primary                       = true
    name                          = "primary"
    public_ip_address_id          = azurerm_public_ip.pip.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = var.subnet_ppln_id
  }
}
