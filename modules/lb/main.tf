data "azurerm_public_ip" "pip" {
  for_each = var.lbs

  name                = each.value.public_ip_name
  resource_group_name = each.value.resource_group_name
}

data "azurerm_network_interface" "nic" {
  for_each = var.vms

  name                = each.value.nic_name
  resource_group_name = each.value.resource_group_name
}

resource "azurerm_lb" "lb" {
  for_each = var.lbs

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "frontend-ip"
    public_ip_address_id = data.azurerm_public_ip.pip[each.key].id
  }
}

resource "azurerm_lb_backend_address_pool" "backend" {
  for_each = var.lbs

  name            = "backend-pool"
  loadbalancer_id = azurerm_lb.lb[each.key].id
}

resource "azurerm_network_interface_backend_address_pool_association" "association" {
  for_each = var.vms

  network_interface_id    = data.azurerm_network_interface.nic[each.key].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.backend["lb1"].id
}

resource "azurerm_lb_probe" "http" {
  for_each = var.lbs

  loadbalancer_id = azurerm_lb.lb[each.key].id
  name            = "http-probe"
  protocol        = "Tcp"
  port            = 80
}

resource "azurerm_lb_rule" "http" {
  for_each = var.lbs

  loadbalancer_id                = azurerm_lb.lb[each.key].id
  name                           = "http-rule"
  protocol                       = "Tcp"

  frontend_port                  = 80
  backend_port                   = 80

  frontend_ip_configuration_name = "frontend-ip"

  backend_address_pool_ids = [
    azurerm_lb_backend_address_pool.backend[each.key].id
  ]

  probe_id = azurerm_lb_probe.http[each.key].id
}