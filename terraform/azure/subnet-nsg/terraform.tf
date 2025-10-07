# Main Vnet subnets
resource "azurerm_subnet" "subnets" {
  for_each             = local.subnets
  name                 = each.key
  address_prefixes     = [each.value["address_space"]]
  resource_group_name  = var.rg_name
  virtual_network_name = "main-vnet"
}
# ----------
# Network Security Groups
resource "azurerm_network_security_group" "nsgs" {
  for_each            = local.subnets
  name                = "${lower(replace(each.key, "_", "-"))}-nsg"
  location            = var.rg_location
  resource_group_name = var.rg_name

  # Ingress rules
  dynamic "security_rule" {
    for_each = toset(each.value.ingress)
    content {
      name                       = "allow-${local.ports[security_rule.value]}-inbound"
      priority                   = 100 + index(each.value.ingress, security_rule.value)
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = security_rule.value
      source_address_prefix      = each.value.ingress_source == "Internet" ? "Internet" : lookup(local.subnet_cidrs, each.value.ingress_source, each.value.ingress_source)
      destination_address_prefix = "*"
    }
  }

  # Additional rules (to add the 22 ssh restriction to VMs)
  dynamic "security_rule" {
    for_each = lookup(local.additional_ingress_rules, each.key, [])
    content {
      name                       = "allow-${local.ports[security_rule.value.port]}-from-${security_rule.value.source}-inbound"
      priority                   = 200 + security_rule.key
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = security_rule.value.port
      source_address_prefix      = lookup(local.subnet_cidrs, security_rule.value.source, security_rule.value.source)
      destination_address_prefix = "*"
    }
  }
  # Egress rules
  dynamic "security_rule" {
    for_each = toset(each.value.egress)
    content {
      name                   = "allow-${local.ports[security_rule.value]}-outbound"
      priority               = 400 + index(each.value.egress, security_rule.value)
      direction              = "Outbound"
      access                 = "Allow"
      protocol               = "Tcp"
      source_port_range      = "*"
      destination_port_range = security_rule.value
      source_address_prefix  = "*"
      destination_address_prefixes = length(each.value.egress_destination) > 0 ? [for dest in each.value.egress_destination :
      dest == "*" ? "*" : lookup(local.subnet_cidrs, dest, dest)] : [var.vnet_as["main_vnet"]]


    }
  }
}

# Associations
resource "azurerm_subnet_network_security_group_association" "subnet_associations" {
  for_each                  = local.subnets
  subnet_id                 = azurerm_subnet.subnets[each.key].id
  network_security_group_id = azurerm_network_security_group.nsgs[each.key].id
}


# agw_subnet = {
#       address_space      = "10.0.1.0/24"
#       ingress            = [80, 443]
#       ingress_source     = "Internet"
#       egress             = [80, 443, 3001]
#       egress_destination = ["frontend_subnet", "backend_subnet"]
#     }

# Extra subnets
resource "azurerm_subnet" "ppln_subnet" {
  name                 = "ppln-subnet"
  address_prefixes     = ["10.1.1.0/28"]
  resource_group_name  = var.rg_name
  virtual_network_name = "pipeline-vnet"
}

resource "azurerm_network_security_group" "ppln_nsg" {
  name                = "ppln-nsg"
  resource_group_name = var.rg_name
  location            = var.rg_location
  security_rule {
    access                       = "Allow"
    direction                    = "Inbound"
    protocol                     = "Tcp"
    source_address_prefix        = "Internet"
    source_port_range            = "*"
    destination_port_range       = local.sonarqube_port
    destination_address_prefixes = ["*"]
    name                         = "allow-sqube-inbound"
    priority                     = 100
  }

  security_rule {
    access                     = "Deny"
    direction                  = "Outbound"
    protocol                   = "Tcp"
    source_address_prefix      = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    destination_address_prefix = "Internet"
    name                       = "deny-internet-outbound"
    priority                   = 900
  }
}

resource "azurerm_subnet" "pe_endpoint" {
  name                              = "private-endpoint-subnet"
  address_prefixes                  = ["10.0.20.0/22"]
  resource_group_name               = var.rg_name
  virtual_network_name              = "main-vnet"
  private_endpoint_network_policies = "Enabled"
}
