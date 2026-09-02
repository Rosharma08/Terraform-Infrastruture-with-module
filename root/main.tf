module "rg" {
  source = "../modules/rg"

  rgs = var.rgs
}


module "vnet_subnet" {
  source = "../modules/vnet_subnets"

  vnets   = var.vnets
  subnets = var.subnets

  depends_on = [
    module.rg
  ]
}


module "pip" {
  source = "../modules/pip"

  pips = var.pips

  depends_on = [
    module.rg
  ]
}

module "nsg" {
  source = "../modules/nsg"

  nsgs      = var.nsgs
  nsg_rules = var.nsg_rules

  depends_on = [
    module.vnet_subnet
  ]
}


module "vm" {

  source = "../modules/vm"

  vms = var.vms

  depends_on = [
    module.vnet_subnet,
    module.nsg,
    module.keyvault
  ]

}


module "bastion" {

  source = "../modules/bastion"

  bastions = var.bastions

  depends_on = [
    module.vnet_subnet,
    module.pip
  ]
}


module "lb" {

  source = "../modules/lb"

  lbs = var.lbs
  vms = var.vms

  depends_on = [
    module.vm,
    module.pip
  ]
}


module "appgw" {

  source = "../modules/appgw"

  appgws = var.appgws
  vms    = var.vms

  depends_on = [
    module.vm,
    module.pip,
    module.vnet_subnet
  ]
}


module "keyvault" {
  source = "../modules/keyvault"

  keyvaults        = var.keyvaults
  keyvault_secrets = var.keyvault_secrets

  depends_on = [
    module.rg
  ]
}
# module "nat_gateway" {

#   source = "../modules/nat_gateway"

#   nat_gateways = var.nat_gateways

#   depends_on = [
#     module.pip,
#     module.vnet_subnet
#   ]

# }