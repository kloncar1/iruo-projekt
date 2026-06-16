# =============================================================================
# main.tf — orkestracija OpenStack okoline
# =============================================================================

# ----------------- IAM: Keystone projekti/korisnici/role (I3) ----------------
module "identity" {
  source = "./modules/identity"

  developers = local.developers
  leads      = local.leads
  prefix     = local.prefix
}

# Vanjska mreža (za floating IP jump hosta i SNAT izlaz na Internet)
data "openstack_networking_network_v2" "external" {
  name = var.external_network_name
}

# --------------------- Upravljačka (hub) mreža -------------------------------
resource "openstack_networking_network_v2" "mgmt" {
  name           = "net-${local.prefix}-mgmt"
  admin_state_up = true
  tags           = local.common_tags
}

resource "openstack_networking_subnet_v2" "mgmt" {
  name            = "subnet-${local.prefix}-mgmt"
  network_id      = openstack_networking_network_v2.mgmt.id
  cidr            = local.mgmt_cidr
  ip_version      = 4
  dns_nameservers = ["8.8.8.8", "1.1.1.1"]
  tags            = local.common_tags
}

resource "openstack_networking_router_v2" "mgmt" {
  name                = "router-${local.prefix}-mgmt"
  admin_state_up      = true
  external_network_id = data.openstack_networking_network_v2.external.id
  tags                = local.common_tags
}

resource "openstack_networking_router_interface_v2" "mgmt" {
  router_id = openstack_networking_router_v2.mgmt.id
  subnet_id = openstack_networking_subnet_v2.mgmt.id
}

# --------------------- Izolirane mreže po programeru (I2.7) ------------------
module "network" {
  source   = "./modules/network"
  for_each = local.developers

  name_prefix         = "${local.prefix}-dev-${each.value.short}"
  subnet_cidr         = local.dev_subnet_cidr[each.key]
  external_network_id = data.openstack_networking_network_v2.external.id
  mgmt_cidr           = local.mgmt_cidr
  tags                = local.common_tags
}

# ------------------------------ SSH ključ ------------------------------------
resource "tls_private_key" "admin" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "private_key" {
  content         = tls_private_key.admin.private_key_openssh
  filename        = "${path.module}/.ssh/id_rsa_techsprint"
  file_permission = "0600"
}

resource "openstack_compute_keypair_v2" "admin" {
  name       = "${local.prefix}-key"
  public_key = tls_private_key.admin.public_key_openssh
}

# --------------------------- Flavor 2 vCPU / 4 GB ----------------------------
resource "openstack_compute_flavor_v2" "moodle" {
  name  = "${local.prefix}-2vcpu-4gb"
  vcpus = var.flavor_vcpus
  ram   = var.flavor_ram_mb
  disk  = 20
}

# ----------------------------- OS slika (Rocky 9) ----------------------------
data "openstack_images_image_v2" "rocky" {
  name        = var.image_name
  most_recent = true
}

# --------- Upravljačka security grupa (SSH s admin izvora na jump/lead) -------
resource "openstack_networking_secgroup_v2" "mgmt" {
  name        = "sg-${local.prefix}-mgmt"
  description = "Upravljacki sloj (jump/lead): SSH s administratorskog izvora"
}

resource "openstack_networking_secgroup_rule_v2" "mgmt_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.admin_ssh_source
  security_group_id = openstack_networking_secgroup_v2.mgmt.id
}

# --------------------- Jump host (mgmt mreža + floating IP) -------------------
module "jump" {
  source = "./modules/compute"

  name_prefix           = "${local.prefix}-jump"
  role                  = "jump"
  image_id              = data.openstack_images_image_v2.rocky.id
  flavor_id             = openstack_compute_flavor_v2.moodle.id
  key_pair_name         = openstack_compute_keypair_v2.admin.name
  network_ids           = [openstack_networking_network_v2.mgmt.id]
  security_group_names  = [openstack_networking_secgroup_v2.mgmt.name]
  instance_count        = 1
  create_floating_ip    = true
  external_network_name = var.external_network_name
  metadata              = local.common_metadata
}

# --------------------------- Voditeljev (lead) VM ----------------------------
module "lead" {
  source   = "./modules/compute"
  for_each = local.leads

  name_prefix          = "${local.prefix}-lead-${each.value.short}"
  role                 = "lead"
  image_id             = data.openstack_images_image_v2.rocky.id
  flavor_id            = openstack_compute_flavor_v2.moodle.id
  key_pair_name        = openstack_compute_keypair_v2.admin.name
  network_ids          = [openstack_networking_network_v2.mgmt.id]
  security_group_names = [openstack_networking_secgroup_v2.mgmt.name]
  instance_count       = 1
  metadata             = local.common_metadata
}

# ------------- Moodle (dev mreža + mgmt mreža, 2 instance HA) ----------------
module "moodle" {
  source   = "./modules/compute"
  for_each = local.developers

  name_prefix          = "${local.prefix}-dev-${each.value.short}-moodle"
  role                 = "moodle"
  image_id             = data.openstack_images_image_v2.rocky.id
  flavor_id            = openstack_compute_flavor_v2.moodle.id
  key_pair_name        = openstack_compute_keypair_v2.admin.name
  network_ids          = [module.network[each.key].network_id, openstack_networking_network_v2.mgmt.id]
  security_group_names = [module.network[each.key].app_secgroup_name, openstack_networking_secgroup_v2.mgmt.name]
  instance_count       = 2
  install_moodle       = true
  metadata             = local.common_metadata
}

# ------------------- Pohrana po programeru (Swift + Manila) ------------------
module "storage" {
  source   = "./modules/storage"
  for_each = local.developers

  name_prefix = "${local.prefix}-dev-${each.value.short}"
  subnet_cidr = local.dev_subnet_cidr[each.key]
  metadata    = local.common_metadata
}

# ------------------- Octavia load balancer ispred Moodlea -------------------
module "lb" {
  source   = "./modules/loadbalancer"
  for_each = local.developers

  name_prefix      = "${local.prefix}-dev-${each.value.short}"
  subnet_id        = module.network[each.key].subnet_id
  member_addresses = module.moodle[each.key].instance_ips
}
