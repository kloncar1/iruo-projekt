# =============================================================================
# modules/storage/outputs.tf
# =============================================================================
output "storage_account_name" {
  description = "Naziv storage accounta."
  value       = azurerm_storage_account.this.name
}

output "storage_account_id" {
  description = "ID storage accounta (opseg least-privilege dodjela)."
  value       = azurerm_storage_account.this.id
}

output "container_name" {
  description = "Naziv blob containera (objektna pohrana)."
  value       = azurerm_storage_container.moodle.name
}

output "file_share_name" {
  description = "Naziv file sharea (datotečna pohrana)."
  value       = azurerm_storage_share.backups.name
}

output "uami_id" {
  description = "ID User-Assigned Managed Identity za Moodle VM-ove."
  value       = azurerm_user_assigned_identity.moodle.id
}

output "uami_client_id" {
  description = "Client ID Managed Identity (za blobfuse/MSI montiranje)."
  value       = azurerm_user_assigned_identity.moodle.client_id
}

output "blob_role" {
  description = "Naziv dodijeljene role za blob (provjera least-privilege)."
  value       = azurerm_role_assignment.blob.role_definition_name
}

output "blob_role_scope" {
  description = "Opseg dodjele role za blob (mora biti sam storage account)."
  value       = azurerm_role_assignment.blob.scope
}
