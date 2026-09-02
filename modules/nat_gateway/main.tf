resource "azurerm_nat_gateway" "nat" {

  for_each = var.nat_gateways

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  sku_name = "Standard"

}



data "azurerm_public_ip" "nat_ip" {

  for_each = var.nat_gateways

  name                = each.value.public_ip_name
  resource_group_name = each.value.resource_group_name

}



resource "azurerm_nat_gateway_public_ip_association" "nat_ip_assoc" {

  for_each = var.nat_gateways

  nat_gateway_id = azurerm_nat_gateway.nat[each.key].id

  public_ip_address_id = data.azurerm_public_ip.nat_ip[each.key].id

}



data "azurerm_subnet" "subnet" {

  for_each = var.nat_gateways

  name                 = each.value.subnet_name

  virtual_network_name = each.value.virtual_network_name

  resource_group_name  = each.value.resource_group_name

}



resource "azurerm_subnet_nat_gateway_association" "subnet_assoc" {

  for_each = var.nat_gateways

  subnet_id = data.azurerm_subnet.subnet[each.key].id

  nat_gateway_id = azurerm_nat_gateway.nat[each.key].id

}