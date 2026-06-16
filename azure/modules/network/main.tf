# =============================================================================
# modules/network/main.tf — izolirana spoke mreža jednog programera
#   - VNet po korisniku (I4.8)
#   - NSG + ASG, least-privilege pravila (I4.7)
#   - izlaz na Internet kroz jump host (jedini javni IP)
#   - peering samo prema hubu (spokes se NE peeraju međusobno -> izolacija)
# =============================================================================

resource "azurerm_virtual_network" "this" {
  name                = "vnet-${var.name_prefix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = [var.address_space]
  tags                = var.tags
}

resource "azurerm_subnet" "app" {
  name                 = "snet-${var.name_prefix}-app"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [var.app_subnet_cidr]
}

# Application Security Group: logičko grupiranje Moodle instanci (I4.7)
resource "azurerm_application_security_group" "app" {
  name                = "asg-${var.name_prefix}-app"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

# Network Security Group aplikacijskog subneta (I4.7)
resource "azurerm_network_security_group" "app" {
  name                = "nsg-${var.name_prefix}-app"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

# SSH dozvoljen ISKLJUČIVO iz jump (bastion) subneta
resource "azurerm_network_security_rule" "allow_ssh_from_jump" {
  name                                       = "Allow-SSH-From-Jump"
  resource_group_name                        = var.resource_group_name
  network_security_group_name                = azurerm_network_security_group.app.name
  priority                                   = 100
  direction                                  = "Inbound"
  access                                     = "Allow"
  protocol                                   = "Tcp"
  source_port_range                          = "*"
  destination_port_range                     = "22"
  source_address_prefix                      = var.jump_subnet_cidr
  destination_application_security_group_ids = [azurerm_application_security_group.app.id]
}

# HTTP/HTTPS dozvoljen unutar VNeta (promet od load balancera prema Moodleu)
resource "azurerm_network_security_rule" "allow_http_vnet" {
  name                                       = "Allow-HTTP-From-VNet"
  resource_group_name                        = var.resource_group_name
  network_security_group_name                = azurerm_network_security_group.app.name
  priority                                   = 110
  direction                                  = "Inbound"
  access                                     = "Allow"
  protocol                                   = "Tcp"
  source_port_range                          = "*"
  destination_port_ranges                    = ["80", "443"]
  source_address_prefix                      = "VirtualNetwork"
  destination_application_security_group_ids = [azurerm_application_security_group.app.id]
}

# Eksplicitna zabrana svakog inbound prometa s Interneta (I4.8)
resource "azurerm_network_security_rule" "deny_internet_inbound" {
  name                        = "Deny-Internet-Inbound"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app.name
  priority                    = 4096
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "Internet"
  destination_address_prefix  = "*"
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}

# Routing: zadana ruta (izlaz na Internet) ide kroz jump host (egress NAT).
# Tako programerski VM-ovi nemaju vlastiti javni IP (I4.8 + zahtjev "izlaz na Internet").
resource "azurerm_route_table" "app" {
  name                = "rt-${var.name_prefix}-app"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_route" "default_via_jump" {
  name                   = "Default-Via-Jump"
  resource_group_name    = var.resource_group_name
  route_table_name       = azurerm_route_table.app.name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = var.jump_private_ip
}

resource "azurerm_subnet_route_table_association" "app" {
  subnet_id      = azurerm_subnet.app.id
  route_table_id = azurerm_route_table.app.id
}

# Peering spoke -> hub i hub -> spoke (NE postoji spoke<->spoke => izolacija) (I4.8)
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                      = "peer-${var.name_prefix}-to-hub"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.this.name
  remote_virtual_network_id = var.hub_vnet_id
  allow_forwarded_traffic   = true
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                      = "peer-hub-to-${var.name_prefix}"
  resource_group_name       = var.hub_resource_group
  virtual_network_name      = var.hub_vnet_name
  remote_virtual_network_id = azurerm_virtual_network.this.id
  allow_forwarded_traffic   = true
}
