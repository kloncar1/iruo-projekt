# =============================================================================
# tests/network.tftest.hcl — jedinični test Neutron mreže.
# Dokazuje I2.7 (izolacija: mreža po programeru) i I2.6 (security grupe).
# =============================================================================
mock_provider "openstack" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "local" {}

variables {
  users_csv = "../data/users.csv"
}

run "neutron_izolacija_i_sigurnost" {
  command = plan

  # I2.7 — izolirana mreža po programeru (2)
  assert {
    condition     = length(module.network) == 2
    error_message = "Mora postojati izolirana mreža za svakog programera (2)."
  }

  # I1.4 — konvencija imenovanja mreže
  assert {
    condition     = alltrue([for k, m in module.network : can(regex("^net-techsprint-testing-dev-", m.network_name))])
    error_message = "Naziv mreže ne prati konvenciju net-techsprint-testing-dev-<ime>."
  }

  # I2.6 — SSH na aplikacijski sloj dopušten ISKLJUČIVO iz upravljačke mreže
  assert {
    condition     = alltrue([for k, m in module.network : m.ssh_source == "10.0.0.0/24"])
    error_message = "SSH mora biti dopušten samo iz upravljačke (mgmt) mreže 10.0.0.0/24."
  }
}
