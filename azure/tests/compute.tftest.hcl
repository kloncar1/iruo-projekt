# =============================================================================
# tests/compute.tftest.hcl — jedinični test compute sloja.
# Dokazuje I3.3/I5.3 (veličina), HA (2 Moodle), I4.5 (2 managed diska), I4.8 (javni IP).
# =============================================================================
mock_provider "azurerm" {}
mock_provider "azuread" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "local" {}

variables {
  users_csv = "../data/users.csv"
}

run "compute_specifikacije_i_javni_ip" {
  command = plan

  # I3.3 / I5.3 — veličina 2 vCPU / 4 GB (B2s ili D2s_v3)
  assert {
    condition = alltrue([for k, m in module.moodle :
      alltrue([for s in m.vm_sizes : contains(["Standard_B2s", "Standard_D2s_v3"], s)])
    ])
    error_message = "Moodle VM mora biti veličine Standard_B2s ili Standard_D2s_v3."
  }

  # Visoka dostupnost — 2 Moodle instance po programeru
  assert {
    condition     = alltrue([for k, m in module.moodle : length(m.vm_names) == 2])
    error_message = "Mora postojati 2 Moodle instance po programeru (HA)."
  }

  # I4.5 — po jedan data disk po instanci (uz OS disk = 2 managed diska)
  assert {
    condition     = alltrue([for k, m in module.moodle : length(m.data_disk_ids) == 2])
    error_message = "Svaki programer mora imati 2 data diska (1 po Moodle instanci)."
  }

  # I4.8 — Moodle instance NEMAJU javni IP
  assert {
    condition     = alltrue([for k, m in module.moodle : length(m.public_ip_ids) == 0])
    error_message = "Moodle instance ne smiju imati javni IP."
  }

  # I4.8 — voditeljev VM nema javni IP (pristup ide kroz jump host)
  assert {
    condition     = alltrue([for k, m in module.lead : length(m.public_ip_ids) == 0])
    error_message = "Voditeljev VM ne smije imati javni IP."
  }

  # I4.8 — jump host je JEDINI s javnim IP-om (točno 1)
  assert {
    condition     = length(module.jump.public_ip_ids) == 1
    error_message = "Jump host mora imati točno jedan javni IP."
  }
}
