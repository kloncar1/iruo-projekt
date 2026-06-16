# =============================================================================
# modules/compute/outputs.tf
# =============================================================================
output "vm_ids" {
  description = "ID-evi instanci."
  value       = openstack_compute_instance_v2.this[*].id
}

output "vm_names" {
  description = "Nazivi instanci."
  value       = openstack_compute_instance_v2.this[*].name
}

output "vm_count" {
  description = "Broj instanci."
  value       = length(openstack_compute_instance_v2.this)
}

output "data_volume_count" {
  description = "Broj data volumena (1 po instanci)."
  value       = length(openstack_blockstorage_volume_v3.data)
}

output "floating_ip_count" {
  description = "Broj floating IP-eva (mora biti 0 osim za jump host)."
  value       = length(openstack_networking_floatingip_v2.this)
}

output "instance_ips" {
  description = "Privatni IP-evi instanci (za članove load balancera)."
  value       = openstack_compute_instance_v2.this[*].access_ip_v4
}
