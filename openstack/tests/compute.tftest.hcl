# =============================================================================
# tests/compute.tftest.hcl — jedinični test Nova/Cinder sloja.
# Dokazuje I3.3 (flavor 2vCPU/4GB), HA (2 Moodle), I2.4 (2 diska), I2.7 (floating IP).
# =============================================================================
mock_provider "openstack" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "local" {}

variables {
  users_csv = "../data/users.csv"
}

run "nova_cinder" {
  command = plan

  # I3.3 — flavor 2 vCPU / 4 GB
  assert {
    condition     = openstack_compute_flavor_v2.moodle.vcpus == 2 && openstack_compute_flavor_v2.moodle.ram == 4096
    error_message = "Flavor mora biti 2 vCPU / 4096 MB."
  }

  # Visoka dostupnost — 2 Moodle instance po programeru
  assert {
    condition     = alltrue([for k, m in module.moodle : m.vm_count == 2])
    error_message = "Mora postojati 2 Moodle instance po programeru (HA)."
  }

  # I2.4 — 2 diska po instanci: boot volumen + data volumen (data_volume_count == 2 po programeru)
  assert {
    condition     = alltrue([for k, m in module.moodle : m.data_volume_count == 2])
    error_message = "Svaki programer mora imati 2 data volumena (1 po Moodle instanci, uz boot volumen)."
  }

  # I2.7 — Moodle instance NEMAJU floating IP
  assert {
    condition     = alltrue([for k, m in module.moodle : m.floating_ip_count == 0])
    error_message = "Moodle instance ne smiju imati floating IP."
  }

  # I2.7 — voditeljev VM nema floating IP
  assert {
    condition     = alltrue([for k, m in module.lead : m.floating_ip_count == 0])
    error_message = "Voditeljev VM ne smije imati floating IP."
  }

  # I2.7 — jump host je JEDINI s floating IP-om
  assert {
    condition     = module.jump.floating_ip_count == 1
    error_message = "Jump host mora imati točno jedan floating IP."
  }
}
