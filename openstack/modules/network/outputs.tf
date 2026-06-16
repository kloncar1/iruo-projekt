# =============================================================================
# modules/network/outputs.tf
# =============================================================================
output "network_id" {
  description = "ID izolirane mreže."
  value       = openstack_networking_network_v2.this.id
}

output "network_name" {
  description = "Naziv mreže."
  value       = openstack_networking_network_v2.this.name
}

output "subnet_id" {
  description = "ID subneta."
  value       = openstack_networking_subnet_v2.this.id
}

output "router_id" {
  description = "ID routera (SNAT izlaz na Internet)."
  value       = openstack_networking_router_v2.this.id
}

output "app_secgroup_id" {
  description = "ID security grupe aplikacijskog sloja."
  value       = openstack_networking_secgroup_v2.app.id
}

output "app_secgroup_name" {
  description = "Naziv security grupe aplikacijskog sloja."
  value       = openstack_networking_secgroup_v2.app.name
}

# --- za testove ---
output "ssh_source" {
  description = "Izvor s kojeg je dopušten SSH (mora biti mgmt mreža)."
  value       = openstack_networking_secgroup_rule_v2.ssh_from_mgmt.remote_ip_prefix
}

output "router_has_external_gw" {
  description = "Ima li router vanjski gateway (egress na Internet)."
  value       = openstack_networking_router_v2.this.external_network_id != ""
}
