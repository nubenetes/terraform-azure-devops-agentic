################################################################################
# Regional Hub Virtual Network, Subnets & Zero-Trust Network Security Groups
################################################################################

resource "azurerm_virtual_network" "hub_vnet" {
  name                = "vnet-hub-${local.instance_environment}"
  location            = azurerm_resource_group.hub_rg.location
  resource_group_name = azurerm_resource_group.hub_rg.name
  address_space       = [var.hub_vnet_cidr]
  tags                = local.tags
}

resource "azurerm_subnet" "azure_firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.hub_rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = [local.firewall_subnet_cidr]
}

resource "azurerm_subnet" "azure_bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.hub_rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = [local.bastion_subnet_cidr]
}

resource "azurerm_subnet" "hub_shared_services" {
  name                 = "snet-hub-shared-services-${local.instance_environment}"
  resource_group_name  = azurerm_resource_group.hub_rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = [local.shared_services_subnet_cidr]
}

resource "azurerm_subnet" "hub_private_endpoints" {
  name                 = "snet-hub-private-endpoints-${local.instance_environment}"
  resource_group_name  = azurerm_resource_group.hub_rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = [local.private_endpoints_subnet_cidr]
}

resource "azurerm_network_security_group" "hub_shared_services" {
  name                = "nsg-hub-shared-${local.instance_environment}"
  location            = azurerm_resource_group.hub_rg.location
  resource_group_name = azurerm_resource_group.hub_rg.name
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

resource "azurerm_subnet_network_security_group_association" "hub_shared_services" {
  subnet_id                 = azurerm_subnet.hub_shared_services.id
  network_security_group_id = azurerm_network_security_group.hub_shared_services.id
}

resource "azurerm_subnet_network_security_group_association" "hub_private_endpoints" {
  subnet_id                 = azurerm_subnet.hub_private_endpoints.id
  network_security_group_id = azurerm_network_security_group.hub_shared_services.id
}
