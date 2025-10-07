output "bastion_ip" {
  value = azurerm_bastion_host.bastion.dns_name
}
