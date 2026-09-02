# Resource Groups
rgs = {
  dev-rg = {
    name     = "dev-rg"
    location = "West US"

    tags = {
      Environment = "Dev"
    }
  }
}

# Virtual Networks
vnets = {
  app-vnet = {
    name                = "app-vnet"
    location            = "West US"
    resource_group_name = "dev-rg"
    address_space       = ["10.0.0.0/16"]

    tags = {
      Environment = "Dev"
    }
  }
}

# Subnets
subnets = {
  vm-subnet = {
    name                 = "vm-subnet"
    resource_group_name  = "dev-rg"
    virtual_network_name = "app-vnet"
    address_prefixes     = ["10.0.1.0/24"]
  }

  AzureBastionSubnet = {
    name                 = "AzureBastionSubnet"
    resource_group_name  = "dev-rg"
    virtual_network_name = "app-vnet"
    address_prefixes     = ["10.0.2.0/24"]
  }

  appgw-subnet = {
    name                 = "appgw-subnet"
    resource_group_name  = "dev-rg"
    virtual_network_name = "app-vnet"
    address_prefixes     = ["10.0.3.0/24"]
  }
}

# Public IPs
pips = {
  bastion-pip = {
    name                = "bastion-pip"
    location            = "West US"
    resource_group_name = "dev-rg"

    allocation_method   = "Static"
    sku                 = "Standard"
  }

  lb-pip = {
    name                = "lb-pip"
    location            = "West US"
    resource_group_name = "dev-rg"

    allocation_method   = "Static"
    sku                 = "Standard"
  }

  appgw-pip = {
    name                = "appgw-pip"
    location            = "West US"
    resource_group_name = "dev-rg"

    allocation_method   = "Static"
    sku                 = "Standard"
  }

  # nat-pip = {
  #   name                = "nat-pip"
  #   location            = "West US"
  #   resource_group_name = "dev-rg"

  #   allocation_method   = "Static"
  #   sku                 = "Standard"
  # }
}

# NSGs
nsgs = {
  web-nsg = {
    name                = "web-nsg"
    location            = "West US"
    resource_group_name = "dev-rg"
  }
}

# NSG Rules
nsg_rules = {
  allow-http = {
    name                       = "allow-http"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"

    resource_group_name = "dev-rg"
    nsg_name            = "web-nsg"
  }

  allow-ssh = {
    name                       = "allow-ssh"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"

    resource_group_name = "dev-rg"
    nsg_name            = "web-nsg"
  }
}

# Key Vault
keyvaults = {
  kv1 = {
    keyvault_name       = "dev-kv-demo001"
    location            = "West US"
    resource_group_name = "dev-rg"
  }
}

keyvault_secrets = {
  vm-password = {
    secret_name  = "vm-password"
    secret_value = "P@ssw0rd123!"
    keyvault_key = "kv1"
  }
}

# Virtual Machines
vms = {
  frontend-vm = {
    name                = "frontend-vm"
    nic_name            = "frontend-nic"
    location            = "West US"
    resource_group_name = "dev-rg"

    subnet_name          = "vm-subnet"
    virtual_network_name = "app-vnet"

    vm_size  = "Standard_D2s_v3"
    username = "azureuser"

    keyvault_name = "dev-kv-demo001"
    secret_name   = "vm-password"
  }

  backend-vm = {
    name                = "backend-vm"
    nic_name            = "backend-nic"
    location            = "West US"
    resource_group_name = "dev-rg"

    subnet_name          = "vm-subnet"
    virtual_network_name = "app-vnet"

    vm_size  = "Standard_D2s_v3"
    username = "azureuser"

    keyvault_name = "dev-kv-demo001"
    secret_name   = "vm-password"
  }
}

lbs = {
  lb1 = {
    name                = "lb1"
    location            = "West US"
    resource_group_name = "dev-rg"

    public_ip_name = "lb-pip"
  }
}

appgws = {
  appgw1 = {
    name                 = "appgw1"
    location             = "West US"
    resource_group_name  = "dev-rg"

    subnet_name          = "appgw-subnet"
    virtual_network_name = "app-vnet"

    public_ip_name       = "appgw-pip"

    min_capacity         = 1
    max_capacity         = 2
  }
}

# nat_gateways = {
#   nat1 = {
#     name                = "nat1"
#     location            = "West US"
#     resource_group_name = "dev-rg"

#     public_ip_name = "nat-pip"

#     subnet_name          = "vm-subnet"
#     virtual_network_name = "app-vnet"
#   }
# }

bastions = {
  bastion1 = {
    name                = "bastion1"
    location            = "West US"
    resource_group_name = "dev-rg"

    subnet_name          = "AzureBastionSubnet"
    virtual_network_name = "app-vnet"

    public_ip_name = "bastion-pip"
  }
}