# =============================================================================
# tests/identity.tftest.hcl — jedinični test IAM sloja.
# Dokazuje I5.2 (korisnici iz CSV-a), I5.4 (least-privilege custom role),
# I5.5 (programer -> vlastiti RG), I5.6 (voditelj -> svi RG-ovi).
# =============================================================================
mock_provider "azurerm" {}
mock_provider "azuread" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "local" {}

variables {
  users_csv = "../data/users.csv"
}

run "iam_korisnici_i_rbac" {
  command = plan

  # I5.2 — broj korisnika odgovara broju redaka u CSV-u (3)
  assert {
    condition     = module.identity.user_count == 3
    error_message = "Mora se kreirati 3 Entra ID korisnika (1 voditelj + 2 programera)."
  }

  # I5.4 — custom role NE smije sadržavati write/delete (least-privilege)
  assert {
    condition     = length(setintersection(toset(module.identity.vm_operator_actions), toset(["Microsoft.Compute/virtualMachines/write", "Microsoft.Compute/virtualMachines/delete"]))) == 0
    error_message = "Custom role ne smije imati write/delete prava (least-privilege)."
  }

  # I5.4/I5.5 — role sadrži start i deallocate (Start/Deallocate akcije)
  assert {
    condition     = length(setintersection(toset(module.identity.vm_operator_actions), toset(["Microsoft.Compute/virtualMachines/start/action", "Microsoft.Compute/virtualMachines/deallocate/action"]))) == 2
    error_message = "Custom role mora dopuštati start i deallocate."
  }

  # I5.5 — svaki programer ima točno jednu dodjelu (na vlastiti RG)
  assert {
    condition     = module.identity.dev_assignment_count == 2
    error_message = "Mora postojati po jedna role dodjela za svakog programera."
  }

  # I5.6 — voditelj ima dodjelu na SVIM RG-ovima: 1 voditelj × (2 dev RG + 1 hub) = 3
  assert {
    condition     = module.identity.lead_assignment_count == 3
    error_message = "Voditelj mora imati pristup svim RG-ovima (2 programerska + hub)."
  }
}
