# =============================================================================
# tests/identity.tftest.hcl — jedinični test Keystone IAM-a.
# Dokazuje I3.4 (korisnici iz CSV-a), I3.5 (programer->vlastiti projekt),
# I3.6 (voditelj->svi projekti), I3.7 (odvojeni projekti/tenanti).
# =============================================================================
mock_provider "openstack" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "local" {}

variables {
  users_csv = "../data/users.csv"
}

run "keystone_iam" {
  command = plan

  # I3.4 — broj korisnika odgovara CSV-u (3)
  assert {
    condition     = module.identity.user_count == 3
    error_message = "Mora se kreirati 3 Keystone korisnika (1 voditelj + 2 programera)."
  }

  # I3.7 — odvojeni projekti/tenanti: 2 programerska + 1 hub = 3
  assert {
    condition     = module.identity.project_count == 3
    error_message = "Mora postojati po projekt za svakog programera + hub (3)."
  }

  # I3.5 — svaki programer ima točno jednu role dodjelu (vlastiti projekt)
  assert {
    condition     = module.identity.dev_assignment_count == 2
    error_message = "Svaki programer mora imati po jednu role dodjelu na vlastitom projektu."
  }

  # I3.6 — voditelj ima dodjelu na SVIM projektima: 1 × (2 dev + 1 hub) = 3
  assert {
    condition     = module.identity.lead_assignment_count == 3
    error_message = "Voditelj mora imati pristup svim projektima (2 programerska + hub)."
  }
}
