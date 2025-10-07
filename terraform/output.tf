output "vnets" {
  value = module.vnets.vnet_as
}
output "bastion" {
  value = module.vm.bastion_ip
}
