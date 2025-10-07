resource "azurerm_virtual_network" "vnets" {
  for_each            = local.vnets
  name                = each.key
  location            = var.rg_location
  resource_group_name = var.rg_name
  address_space       = [each.value.address_space]
}

resource "azurerm_virtual_network_peering" "peerings" {
  for_each                  = local.vnet_peerings
  virtual_network_name      = azurerm_virtual_network.vnets[each.value.source_vnet].name
  remote_virtual_network_id = azurerm_virtual_network.vnets[each.value.target_vnet].id
  name                      = each.key
  resource_group_name       = var.rg_name
  allow_forwarded_traffic   = true
}
