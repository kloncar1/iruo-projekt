# =============================================================================
# modules/storage/main.tf — pohrana po programeru + least-privilege pristup
#   - Blob container (objektna pohrana za Moodle datoteke)  (I4.4)
#   - File share (datotečna pohrana za backupe)             (I4.4)
#   - User-Assigned Managed Identity za Moodle VM-ove       (I4.6)
#   - Role assignmenti SCOPE-ani na sam storage account (least-privilege)
# =============================================================================

# Naziv storage accounta (3-24, mala slova/brojke). Determinističan kako bi bio
# poznat već u `plan` fazi (potreban cloud-initu za montiranje Bloba/Files).
resource "azurerm_storage_account" "this" {
  name                            = substr(lower("st${var.short}techsprinttest"), 0, 24)
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = var.account_tier
  account_replication_type        = var.replication_type
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false # bez anonimnog javnog pristupa blobovima
  tags                            = var.tags
}

# Objektna pohrana: privatni blob container za Moodle datoteke
resource "azurerm_storage_container" "moodle" {
  name                  = var.container_name
  storage_account_name  = azurerm_storage_account.this.name
  container_access_type = "private"
}

# Datotečna pohrana: file share za sigurnosne kopije
resource "azurerm_storage_share" "backups" {
  name                 = var.file_share_name
  storage_account_name = azurerm_storage_account.this.name
  quota                = var.file_share_quota_gb
}

# Managed Identity koju koriste Moodle VM-ovi (bez tajni/ključeva u kodu)
resource "azurerm_user_assigned_identity" "moodle" {
  name                = "mi-${var.name_prefix}-moodle"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

# Least-privilege: pristup blobovima samo na OVOM storage accountu (ne na RG/pretplati)
resource "azurerm_role_assignment" "blob" {
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.moodle.principal_id
}

# Least-privilege: SMB pristup file shareu samo na OVOM storage accountu
resource "azurerm_role_assignment" "files" {
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage File Data SMB Share Contributor"
  principal_id         = azurerm_user_assigned_identity.moodle.principal_id
}

# Omogućuje cloud-initu dohvat ključa za SMB montiranje putem MSI (bez tajni u kodu)
resource "azurerm_role_assignment" "files_key" {
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage Account Key Operator Service Role"
  principal_id         = azurerm_user_assigned_identity.moodle.principal_id
}
