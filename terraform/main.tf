module "rg" {
  source          = "./azure/rg"
  rg_location     = var.resource_group_location
  rg_name         = var.resource_group_name
  author          = var.author
  resource_prefix = var.resource_prefix
}

module "vnets" {
  source          = "./azure/vnet"
  rg_location     = var.resource_group_location
  rg_name         = var.resource_group_name
  author          = var.author
  resource_prefix = var.resource_prefix
}

module "subnets" {
  source          = "./azure/subnet-nsg"
  rg_location     = var.resource_group_location
  rg_name         = var.resource_group_name
  vnet_as         = module.vnets.vnet_as
  author          = var.author
  resource_prefix = var.resource_prefix
}

module "vm" {
  source           = "./azure/vm"
  rg_location      = var.resource_group_location
  rg_name          = var.resource_group_name
  author           = var.author
  resource_prefix  = var.resource_prefix
  subnet_ids       = module.subnets.subnet_ids
  admin_pswd       = var.admin_pswd # TODO
  vnet_ids         = module.vnets.vnet_ids
  ansible_repo_url = "#TODO"
  backend_url      = "#TODO"
  DB_HOST          = module.db.db_server
  DB_PORT          = "1433"
  kvault_name      = module.kv.kv_name
  registry_name    = module.cr.cr_name
  subnet_ppln_id   = module.subnets.subnet_ppln_id
}

module "kv" {
  source          = "./azure/kv"
  rg_location     = var.resource_group_location
  rg_name         = var.resource_group_name
  author          = var.author
  resource_prefix = var.resource_prefix
  secrets         = var.secrets
  pe_subnet_id    = module.subnets.pe_subnet_id
  vnet_ids        = module.vnets.vnet_ids
  tenant_id       = module.ad.tenant_id
  subnet_ids      = module.subnets.subnet_ids
}

module "ad" {
  source          = "./azure/ad"
  rg_location     = var.resource_group_location
  rg_name         = var.resource_group_name
  author          = var.author
  resource_prefix = var.resource_prefix
  kv_id           = module.kv.kv_id
  cr_id           = module.cr.cr_id
}

module "cr" {
  source          = "./azure/cr"
  rg_location     = var.resource_group_location
  rg_name         = var.resource_group_name
  author          = var.author
  resource_prefix = var.resource_prefix
  tenant_id       = module.ad.tenant_id
  subnet_cidrs    = module.subnets.subnet_cidrs
  secrets         = var.secrets
}

module "db" {
  source          = "./azure/db"
  rg_location     = var.resource_group_location
  rg_name         = var.resource_group_name
  author          = var.author
  resource_prefix = var.resource_prefix
  db_admin        = var.db_admin
  db_password     = var.db_password
  pe_subnet_id    = module.subnets.pe_subnet_id
  vnet_ids        = module.vnets.vnet_ids
}
