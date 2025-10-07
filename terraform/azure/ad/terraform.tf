resource "azurerm_user_assigned_identity" "vmss_frontend" {
  name                = "id-vmss-frontend"
  resource_group_name = var.rg_name
  location            = var.rg_location
}
resource "azurerm_user_assigned_identity" "vmss_backend" {
  name                = "id-vmss-backend"
  resource_group_name = var.rg_name
  location            = var.rg_location
}
resource "azurerm_role_assignment" "vmss_frontend_kv" {
  scope                = var.kv_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.vmss_frontend.principal_id
}

resource "azurerm_role_assignment" "vmss_backend_kv" {
  scope                = var.kv_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.vmss_backend.principal_id
}

# resource "azurerm_role_assignment" "vmss_frontend_acr" {
#   scope                = var.cr_id
#   role_definition_name = "AcrPull"
#   principal_id         = azurerm_user_assigned_identity.vmss_frontend.principal_id
# }

# resource "azurerm_role_assignment" "vmss_backend_acr" {
#   scope                = var.cr_id
#   role_definition_name = "AcrPull"
#   principal_id         = azurerm_user_assigned_identity.vmss_backend.principal_id
# }

resource "azurerm_role_assignment" "terraform_kv" {
  scope                = var.kv_id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}
