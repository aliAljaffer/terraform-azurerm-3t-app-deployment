output "vnet_as" {
  value = { for vnet in azurerm_virtual_network.vnets : vnet.name => one(vnet.address_space) }
}
output "vnet_ids" {
  value = { for vnet in azurerm_virtual_network.vnets : vnet.name => vnet.id }
}
