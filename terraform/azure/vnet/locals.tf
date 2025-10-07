locals {
  vnets = {
    main_vnet = {
      address_space = "10.0.0.0/16"
    }
    ppln_vnet = {
      address_space = "10.10.0.0/16"
    }
  }
  vnet_peerings = {
    ppln_to_main = {
      source_vnet = "ppln_vnet"
      target_vnet = "main_vnet"
    }
    main_to_ppln = {
      source_vnet = "main_vnet"
      target_vnet = "ppln_vnet"
    }
  }
}
