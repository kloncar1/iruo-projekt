# =============================================================================
# modules/network/main.tf — izolirana mreža jednog programera (I2)
#   - vlastita mreža + subnet (izolacija; instance različitih programera ne
#     komuniciraju jer su na odvojenim mrežama)               (I2.7)
#   - router s vanjskim gatewayom -> SNAT izlaz na Internet bez floating IP-a
#   - security grupa: SSH samo iz upravljačke mreže, HTTP unutar mreže (I2.6)
# =============================================================================
resource "openstack_networking_network_v2" "this" {
  name           = "net-${var.name_prefix}"
  admin_state_up = true
  tags           = var.tags
}

resource "openstack_networking_subnet_v2" "this" {
  name            = "subnet-${var.name_prefix}"
  network_id      = openstack_networking_network_v2.this.id
  cidr            = var.subnet_cidr
  ip_version      = 4
  dns_nameservers = ["8.8.8.8", "1.1.1.1"] # izlaz na Internet (DNS) za preuzimanje paketa
  tags            = var.tags
}

resource "openstack_networking_router_v2" "this" {
  name                = "router-${var.name_prefix}"
  admin_state_up      = true
  external_network_id = var.external_network_id # SNAT egress na Internet
  tags                = var.tags
}

resource "openstack_networking_router_interface_v2" "this" {
  router_id = openstack_networking_router_v2.this.id
  subnet_id = openstack_networking_subnet_v2.this.id
}

# Security grupa aplikacijskog sloja (default: egress dozvoljen, ingress zabranjen)
resource "openstack_networking_secgroup_v2" "app" {
  name        = "sg-${var.name_prefix}-app"
  description = "Moodle aplikacijski sloj (least-privilege)"
}

# SSH dozvoljen ISKLJUČIVO iz upravljačke (mgmt) mreže -> preko jump hosta
resource "openstack_networking_secgroup_rule_v2" "ssh_from_mgmt" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.mgmt_cidr
  security_group_id = openstack_networking_secgroup_v2.app.id
}

# HTTP unutar vlastite mreže (promet od load balancera prema Moodleu)
resource "openstack_networking_secgroup_rule_v2" "http_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = var.subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.app.id
}
