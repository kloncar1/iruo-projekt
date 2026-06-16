# =============================================================================
# tests/storage.tftest.hcl — jedinični test storage sloja.
# Dokazuje I4.4 (Blob+Files) i I4.6 (least-privilege ROLA).
# Opseg dodjele (scope = sam storage account) dokazuje se statički:
#   scripts/verify_least_privilege.sh  (jer je ID poznat tek nakon apply-a).
# =============================================================================
mock_provider "azurerm" {}
mock_provider "azuread" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "local" {}

variables {
  users_csv = "../data/users.csv"
}

run "pohrana_i_least_privilege" {
  command = plan

  # I4.4 — po jedna instanca pohrane za svakog programera
  assert {
    condition     = length(module.storage) == 2
    error_message = "Mora postojati pohrana za svakog programera (2)."
  }

  # I4.4 — Blob container (objektna) i File share (datotečna) ispravnih naziva
  assert {
    condition     = alltrue([for k, m in module.storage : m.container_name == "moodledata"])
    error_message = "Nedostaje blob container 'moodledata' (objektna pohrana)."
  }
  assert {
    condition     = alltrue([for k, m in module.storage : m.file_share_name == "backups"])
    error_message = "Nedostaje file share 'backups' (datotečna pohrana)."
  }

  # I4.6 — dodijeljena role je least-privilege DATA role, ne Owner/Contributor
  assert {
    condition     = alltrue([for k, m in module.storage : m.blob_role == "Storage Blob Data Contributor"])
    error_message = "Blob role mora biti 'Storage Blob Data Contributor' (least-privilege)."
  }
}
