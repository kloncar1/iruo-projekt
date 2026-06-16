# =============================================================================
# tests/loadbalancer.tftest.hcl — jedinični test LB sloja.
# Dokazuje I4.3 (interni LB, Standard) + HA (2 člana) + izolacija (bez javnog IP-a).
# =============================================================================
mock_provider "azurerm" {}
mock_provider "azuread" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "local" {}

variables {
  users_csv = "../data/users.csv"
}

run "load_balancer" {
  command = plan

  # I4.3 — LB postoji za svakog programera
  assert {
    condition     = length(module.lb) == 2
    error_message = "Mora postojati load balancer za svakog programera (2)."
  }

  # I4.3 — Standard SKU
  assert {
    condition     = alltrue([for k, m in module.lb : m.lb_sku == "Standard"])
    error_message = "Load balancer mora biti Standard SKU."
  }

  # Izolacija — interni LB nema javni IP
  assert {
    condition     = alltrue([for k, m in module.lb : m.has_public_ip == false])
    error_message = "Load balancer mora biti interni (bez javnog IP-a)."
  }

  # Visoka dostupnost — 2 Moodle instance u backend poolu
  assert {
    condition     = alltrue([for k, m in module.lb : m.member_count == 2])
    error_message = "Backend pool mora imati 2 Moodle instance (HA)."
  }

  # Health probe na HTTP portu
  assert {
    condition     = alltrue([for k, m in module.lb : m.probe_port == 80])
    error_message = "Health probe mora biti na portu 80."
  }
}
