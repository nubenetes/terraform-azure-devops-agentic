resource "azurerm_virtual_network" "my_vnet" {
  name                = "vnet-${var.Enterprise_product}-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  address_space       = ["${var.vnet_cidr}"]
  tags                = local.tags
  depends_on = [
    azurerm_resource_group.appcore_rg,
  ]
}

resource "azurerm_subnet" "appcore_agw" {
  name                 = "snet-${var.Enterprise_product}-${local.instance_environment}"
  resource_group_name  = azurerm_resource_group.appcore_rg.name
  virtual_network_name = "vnet-${var.Enterprise_product}-${local.instance_environment}"
  address_prefixes     = ["${var.subnet_cidr}"]
  depends_on = [
    azurerm_resource_group.appcore_rg,
    azurerm_virtual_network.my_vnet,
  ]
}



##################################################################################################################################
# add a route table with a UDR allowing direct internet access for the subnet my application gateway was deployed to.
# https://github.com/hashicorp/terraform-provider-azurerm/issues/7889
# resource "azurerm_route_table" "appcore_agw" {
#   name                = local.agw_route_table_name
#   location            = azurerm_resource_group.appcore_rg.location
#   resource_group_name = azurerm_resource_group.appcore_rg.name
#   route {
#     name                   = local.user_defined_route_name
#     address_prefix         = "0.0.0.0/0"
#     next_hop_type          = "Internet"
#   }
# }
# resource "azurerm_subnet_route_table_association" "appcore_agw" {
#   subnet_id      = azurerm_subnet.appcore_agw.id
#   route_table_id = azurerm_route_table.appcore_agw.id
#   depends_on = [
#     azurerm_subnet.appcore_agw,
#     azurerm_route_table.appcore_agw,
#   ]
# }
##################################################################################################################################


resource "azurerm_public_ip" "appcore_agw" {
  name                = "pip-agw-${var.Enterprise_product}-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.availability_zones
  tags                = local.tags
  # agw-appcore-myclient-dev with SKU Standard_v2 can only reference public ip with Standard SKU
  # Static IP allocation must be used when creating Standard SKU public IP addresses
  depends_on = [
    azurerm_resource_group.appcore_rg,
  ]
}

################################################################################
# CAF-2026 Micro-Segmentation: Private Endpoints & WebApp Subnets, NSGs & Peering
################################################################################

resource "azurerm_subnet" "appcore_private_endpoints" {
  name                 = "snet-pe-${var.Enterprise_product}-${local.instance_environment}"
  resource_group_name  = azurerm_resource_group.appcore_rg.name
  virtual_network_name = azurerm_virtual_network.my_vnet.name
  address_prefixes     = [var.private_endpoints_subnet_cidr]
}

resource "azurerm_subnet" "appcore_webapps" {
  name                 = "snet-webapps-${var.Enterprise_product}-${local.instance_environment}"
  resource_group_name  = azurerm_resource_group.appcore_rg.name
  virtual_network_name = azurerm_virtual_network.my_vnet.name
  address_prefixes     = [var.webapps_vnet_integration_subnet_cidr]

  delegation {
    name = "appservice-delegation"
    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

resource "azurerm_network_security_group" "appcore_agw" {
  name                = "nsg-agw-${var.Enterprise_product}-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  tags                = local.tags

  security_rule {
    name                       = "AllowGatewayManagerControlPlane"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "65200-65535"
    source_address_prefix      = "GatewayManager"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTPSInbound"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTPInboundRedirect"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowAzureLoadBalancer"
    priority                   = 130
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "appcore_agw" {
  subnet_id                 = azurerm_subnet.appcore_agw.id
  network_security_group_id = azurerm_network_security_group.appcore_agw.id
}

resource "azurerm_network_security_group" "appcore_internal" {
  name                = "nsg-internal-${var.Enterprise_product}-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  tags                = local.tags

  security_rule {
    name                       = "AllowVNetInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "DenyInternetInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "appcore_private_endpoints" {
  subnet_id                 = azurerm_subnet.appcore_private_endpoints.id
  network_security_group_id = azurerm_network_security_group.appcore_internal.id
}

resource "azurerm_subnet_network_security_group_association" "appcore_webapps" {
  subnet_id                 = azurerm_subnet.appcore_webapps.id
  network_security_group_id = azurerm_network_security_group.appcore_internal.id
}

resource "azurerm_virtual_network_peering" "appcore_to_hub" {
  count                        = var.enable_hub_peering && var.hub_vnet_id != "" ? 1 : 0
  name                         = "peer-${var.Enterprise_product}-${local.instance_environment}-to-hub"
  resource_group_name          = azurerm_resource_group.appcore_rg.name
  virtual_network_name         = azurerm_virtual_network.my_vnet.name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
}
