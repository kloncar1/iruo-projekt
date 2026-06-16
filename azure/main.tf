# =============================================================================
# main.tf — vrhovna orkestracija Azure okoline
#   HUB (zajednički): jump host (javni IP) + voditeljev VM + središnja mreža
#   SPOKE (po programeru): izolirana VNet, peerana samo na hub (ne međusobno)
# =============================================================================

# --------------------------- HUB: resource group ----------------------------
resource "azurerm_resource_group" "hub" {
  name     = "rg-${local.hub_name_prefix}"
  location = var.location
  tags     = local.common_tags
}

# --------------------------- HUB: virtualna mreža ----------------------------
resource "azurerm_virtual_network" "hub" {
  name                = "vnet-${local.hub_name_prefix}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  address_space       = [local.hub_address_space]
  tags                = local.common_tags
}

resource "azurerm_subnet" "hub_jump" {
  name                 = "snet-${local.hub_name_prefix}-jump"
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [local.hub_jump_subnet]
}

resource "azurerm_subnet" "hub_mgmt" {
  name                 = "snet-${local.hub_name_prefix}-mgmt"
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [local.hub_mgmt_subnet]
}

# NSG jump (bastion) subneta — SSH samo s administratorskog izvora, ostalo zabrana
resource "azurerm_network_security_group" "jump" {
  name                = "nsg-${local.hub_name_prefix}-jump"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  tags                = local.common_tags

  security_rule {
    name                       = "Allow-SSH-Admin"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.admin_ssh_source
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Deny-All-Inbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "jump" {
  subnet_id                 = azurerm_subnet.hub_jump.id
  network_security_group_id = azurerm_network_security_group.jump.id
}

# NSG mgmt subneta (voditeljev VM) — dostupan samo iz jump subneta, bez Interneta
resource "azurerm_network_security_group" "mgmt" {
  name                = "nsg-${local.hub_name_prefix}-mgmt"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  tags                = local.common_tags

  security_rule {
    name                       = "Allow-SSH-From-Jump"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = local.hub_jump_subnet
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Deny-Internet-Inbound"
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

resource "azurerm_subnet_network_security_group_association" "mgmt" {
  subnet_id                 = azurerm_subnet.hub_mgmt.id
  network_security_group_id = azurerm_network_security_group.mgmt.id
}

# ------------------- SPOKE: resource group po programeru ---------------------
# (I5.7 — logična hijerarhija RG-ova; svaki programer ima svoj RG za izolaciju)
resource "azurerm_resource_group" "dev" {
  for_each = local.developers
  name     = "rg-${local.dev_name_prefix[each.key]}"
  location = var.location
  tags     = merge(local.common_tags, { owner = each.value.short, role = "developer" })
}

# ------------------- SPOKE: mrežni modul po programeru -----------------------
module "network" {
  source   = "./modules/network"
  for_each = local.developers

  name_prefix         = local.spoke[each.key].name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.dev[each.key].name

  address_space   = local.spoke[each.key].address_space
  app_subnet_cidr = local.spoke[each.key].app_subnet

  hub_vnet_id        = azurerm_virtual_network.hub.id
  hub_vnet_name      = azurerm_virtual_network.hub.name
  hub_resource_group = azurerm_resource_group.hub.name
  jump_subnet_cidr   = local.hub_jump_subnet
  jump_private_ip    = local.jump_private_ip

  tags = merge(local.common_tags, { owner = each.value.short, role = "developer" })
}

# ----------------------------- SSH ključ -------------------------------------
# Generira se lokalno; privatni ključ se sprema na disk (gitignored) za pristup.
resource "tls_private_key" "admin" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "private_key" {
  content         = tls_private_key.admin.private_key_openssh
  filename        = "${path.module}/.ssh/id_rsa_techsprint"
  file_permission = "0600"
}

# --------------------- HUB compute: jump host (bastion) ----------------------
# Jedini javni IP u okolini; služi i kao egress (IP forwarding) za spokes.
module "jump" {
  source = "./modules/compute"

  name_prefix          = "${local.prefix}-jump"
  role                 = "jump"
  location             = var.location
  resource_group_name  = azurerm_resource_group.hub.name
  subnet_id            = azurerm_subnet.hub_jump.id
  vm_size              = var.vm_size
  admin_username       = var.admin_username
  ssh_public_key       = tls_private_key.admin.public_key_openssh
  instance_count       = 1
  create_public_ip     = true
  enable_ip_forwarding = true
  static_private_ip    = local.jump_private_ip
  data_disk_size_gb    = 8
  tags                 = merge(local.common_tags, { role = "jump" })
}

# ----------------- HUB compute: voditeljev (lead) VM -------------------------
module "lead" {
  source   = "./modules/compute"
  for_each = local.leads

  name_prefix         = "${local.prefix}-lead-${each.value.short}"
  role                = "lead"
  location            = var.location
  resource_group_name = azurerm_resource_group.hub.name
  subnet_id           = azurerm_subnet.hub_mgmt.id
  vm_size             = var.vm_size
  admin_username      = var.admin_username
  ssh_public_key      = tls_private_key.admin.public_key_openssh
  instance_count      = 1
  data_disk_size_gb   = 8
  tags                = merge(local.common_tags, { role = "lead", owner = each.value.short })
}

# ------------------- SPOKE storage: Blob + Files po programeru ---------------
module "storage" {
  source   = "./modules/storage"
  for_each = local.developers

  name_prefix         = local.spoke[each.key].name_prefix
  short               = each.value.short
  location            = var.location
  resource_group_name = azurerm_resource_group.dev[each.key].name
  tags                = merge(local.common_tags, { role = "storage", owner = each.value.short })
}

# ------------- SPOKE compute: 2 Moodle instance po programeru (HA) -----------
module "moodle" {
  source   = "./modules/compute"
  for_each = local.developers

  name_prefix                    = "${local.spoke[each.key].name_prefix}-moodle"
  role                           = "moodle"
  location                       = var.location
  resource_group_name            = azurerm_resource_group.dev[each.key].name
  subnet_id                      = module.network[each.key].app_subnet_id
  application_security_group_ids = [module.network[each.key].app_asg_id]
  vm_size                        = var.vm_size
  admin_username                 = var.admin_username
  ssh_public_key                 = tls_private_key.admin.public_key_openssh
  instance_count                 = 2
  data_disk_size_gb              = 32
  identity_ids                   = [module.storage[each.key].uami_id]
  mount_storage                  = true
  install_moodle                 = true
  blob_account                   = module.storage[each.key].storage_account_name
  blob_container                 = module.storage[each.key].container_name
  file_share                     = module.storage[each.key].file_share_name
  tags                           = merge(local.common_tags, { role = "moodle", owner = each.value.short })
}

# ------------- SPOKE load balancer: interni LB ispred 2 Moodle instance ------
module "lb" {
  source   = "./modules/loadbalancer"
  for_each = local.developers

  name_prefix         = local.spoke[each.key].name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.dev[each.key].name
  subnet_id           = module.network[each.key].app_subnet_id
  backend_nic_ids     = module.moodle[each.key].nic_ids
  lb_type             = var.lb_type
  tags                = merge(local.common_tags, { role = "lb", owner = each.value.short })
}

# ----------------- IAM: Entra ID korisnici/grupe + RBAC (I5) -----------------
module "identity" {
  source = "./modules/identity"

  developers      = local.developers
  leads           = local.leads
  dev_rg_ids      = { for k, rg in azurerm_resource_group.dev : k => rg.id }
  hub_rg_id       = azurerm_resource_group.hub.id
  subscription_id = coalesce(var.subscription_id, "00000000-0000-0000-0000-000000000000")
  dev_rg_names    = { for k in keys(local.developers) : k => "rg-${local.dev_name_prefix[k]}" }
  hub_rg_name     = "rg-${local.hub_name_prefix}"
}
