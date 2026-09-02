data "azurerm_subnet" "appgw_subnet" {

  for_each = var.appgws

  name                 = each.value.subnet_name
  virtual_network_name = each.value.virtual_network_name
  resource_group_name  = each.value.resource_group_name
}
data "azurerm_public_ip" "pip" {

  for_each = var.appgws

  name                = each.value.public_ip_name
  resource_group_name = each.value.resource_group_name
}
data "azurerm_network_interface" "nic" {

  for_each = var.vms

  name                = each.value.nic_name
  resource_group_name = each.value.resource_group_name
}
resource "azurerm_application_gateway" "appgw" {

  for_each = var.appgws

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name


  sku {
    name = "Standard_v2"
    tier = "Standard_v2"
  }
  autoscale_configuration {
  min_capacity = each.value.min_capacity
  max_capacity = each.value.max_capacity
}


  gateway_ip_configuration {

    name      = "appgw-ip-config"
    subnet_id = data.azurerm_subnet.appgw_subnet[each.key].id
  }


  frontend_ip_configuration {

    name                 = "frontend-ip"
    public_ip_address_id = data.azurerm_public_ip.pip[each.key].id
  }


  frontend_port {

    name = "http-port"
    port = 80
  }


  backend_address_pool {

    name = "backend-pool"

    ip_addresses = [
      for nic in data.azurerm_network_interface.nic :
      nic.private_ip_address
    ]
  }


  backend_http_settings {

    name                  = "http-setting"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
  }


  http_listener {

    name                           = "listener"
    frontend_ip_configuration_name = "frontend-ip"
    frontend_port_name             = "http-port"
    protocol                       = "Http"
  }


  request_routing_rule {

    name      = "rule"
    rule_type = "Basic"
    priority  = 100

    http_listener_name = "listener"

    backend_address_pool_name = "backend-pool"

    backend_http_settings_name = "http-setting"
  }
}
