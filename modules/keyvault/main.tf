data "azurerm_client_config" "current" {}


resource "azurerm_key_vault" "kv" {

  for_each = var.keyvaults

  name                = each.value.keyvault_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  rbac_authorization_enabled  = false
  tenant_id = data.azurerm_client_config.current.tenant_id

  sku_name = "standard"

  soft_delete_retention_days = 7

  purge_protection_enabled = false

  enabled_for_disk_encryption = true

  enabled_for_template_deployment = true

  enabled_for_deployment = true


  access_policy {

    tenant_id = data.azurerm_client_config.current.tenant_id

    object_id = data.azurerm_client_config.current.object_id


    secret_permissions = [
      "Get",
      "Set",
      "List",
      "Delete",
      "Recover",
      "Backup",
      "Restore"
    ]

  }
}


resource "azurerm_key_vault_secret" "secret" {

  for_each = var.keyvault_secrets

  name  = each.value.secret_name
  value = each.value.secret_value

  key_vault_id = azurerm_key_vault.kv[each.value.keyvault_key].id
}