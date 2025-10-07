resource "azurerm_container_registry" "cr" {
  name                = "proj2registry"
  resource_group_name = var.rg_name
  location            = var.rg_location
  sku                 = "Standard"

  public_network_access_enabled = true
  anonymous_pull_enabled        = true
  network_rule_bypass_option    = "AzureServices"


}
