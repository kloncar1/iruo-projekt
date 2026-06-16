# =============================================================================
# modules/identity/outputs.tf
# =============================================================================
output "user_count" {
  description = "Broj kreiranih Entra ID korisnika (iz CSV-a)."
  value       = length(azuread_user.this)
}

output "developers_group" {
  description = "Naziv grupe programera."
  value       = azuread_group.developers.display_name
}

output "leads_group" {
  description = "Naziv grupe voditelja."
  value       = azuread_group.leads.display_name
}

output "vm_operator_actions" {
  description = "Akcije custom role (za provjeru least-privilege)."
  value       = local.vm_operator_actions
}

output "custom_role_name" {
  description = "Naziv custom RBAC role."
  value       = azurerm_role_definition.vm_operator.name
}

output "dev_assignment_count" {
  description = "Broj role dodjela programerima (po jedna, vlastiti RG)."
  value       = length(azurerm_role_assignment.dev)
}

output "lead_assignment_count" {
  description = "Broj role dodjela voditeljima (svaki voditelj × svi RG-ovi)."
  value       = length(azurerm_role_assignment.lead)
}
