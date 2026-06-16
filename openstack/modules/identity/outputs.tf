# =============================================================================
# modules/identity/outputs.tf
# =============================================================================
output "project_count" {
  description = "Ukupan broj projekata (programerski + hub)."
  value       = length(openstack_identity_project_v3.dev) + 1
}

output "dev_project_ids" {
  description = "Mapa ID-eva projekata po programeru."
  value       = { for k, p in openstack_identity_project_v3.dev : k => p.id }
}

output "hub_project_id" {
  description = "ID hub projekta."
  value       = openstack_identity_project_v3.hub.id
}

output "user_count" {
  description = "Broj kreiranih Keystone korisnika (iz CSV-a)."
  value       = length(openstack_identity_user_v3.this)
}

output "dev_assignment_count" {
  description = "Broj role dodjela programerima (po jedna, vlastiti projekt)."
  value       = length(openstack_identity_role_assignment_v3.dev)
}

output "lead_assignment_count" {
  description = "Broj role dodjela voditeljima (svaki voditelj × svi projekti)."
  value       = length(openstack_identity_role_assignment_v3.lead)
}

output "developers_group" {
  description = "Naziv grupe programera."
  value       = openstack_identity_group_v3.developers.name
}
