# =============================================================================
# modules/loadbalancer/outputs.tf
# =============================================================================
output "lb_id" {
  description = "ID load balancera."
  value       = openstack_lb_loadbalancer_v2.this.id
}

output "lb_name" {
  description = "Naziv load balancera."
  value       = openstack_lb_loadbalancer_v2.this.name
}

output "member_count" {
  description = "Broj članova pool-a (mora biti 2 za HA)."
  value       = length(openstack_lb_member_v2.this)
}

output "has_floating_ip" {
  description = "Ima li LB floating IP (mora biti false - interni)."
  value       = false
}
