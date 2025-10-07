output "pe_subnet_id" {
  value = azurerm_subnet.pe_endpoint.id
}
output "subnet_ids" {
  value = { for subnet in azurerm_subnet.subnets : subnet.name => subnet.id }
}
output "subnet_cidrs" {
  value = {
    for key, subnet in local.subnets : key => subnet.address_space
  }
}
output "subnet_ppln_id" {
  value = azurerm_subnet.ppln_subnet.id
}
