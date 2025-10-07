resource "azurerm_key_vault" "kvault" {
  resource_group_name           = var.rg_name
  location                      = var.rg_location
  name                          = "${var.author}-${replace(substr(uuid(), 0, 5), "-", "")}-kv"
  sku_name                      = "standard"
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  enabled_for_deployment        = true
  public_network_access_enabled = false
  rbac_authorization_enabled    = true

  network_acls {
    bypass                     = "AzureServices"
    default_action             = "Deny"
    virtual_network_subnet_ids = values(var.subnet_ids)
  }
}

# resource "azurerm_key_vault_secret" "mysecrets" {
#   for_each     = var.secrets
#   name         = each.key
#   value        = each.value
#   key_vault_id = azurerm_key_vault.kvault.id
# }

resource "azurerm_private_endpoint" "kv" {
  name                = "pe-keyvault"
  location            = var.rg_location
  resource_group_name = var.rg_name
  subnet_id           = var.pe_subnet_id

  private_service_connection {
    name                           = "kv-privatelink"
    private_connection_resource_id = azurerm_key_vault.kvault.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }
}

# DNS for private endpoint
resource "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = var.rg_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "kv" {
  name                  = "kv-dns-link"
  resource_group_name   = var.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.kv.name
  virtual_network_id    = var.vnet_ids["main_vnet"]
}
