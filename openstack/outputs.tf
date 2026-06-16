# =============================================================================
# outputs.tf
# =============================================================================
output "developers" {
  description = "Ključevi programera iz CSV-a."
  value       = keys(local.developers)
}

output "leads" {
  description = "Ključevi voditelja iz CSV-a."
  value       = keys(local.leads)
}

output "project_count" {
  description = "Broj Keystone projekata (tenanta)."
  value       = module.identity.project_count
}
