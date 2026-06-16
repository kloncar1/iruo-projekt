# =============================================================================
# tests/storage_lb.tftest.hcl — jedinični test pohrane i LB-a.
# Dokazuje I2.5 (Swift+Manila, least-privilege) i I2.3 (Octavia LB, HA).
# =============================================================================
mock_provider "openstack" {}
mock_provider "random" {}
mock_provider "tls" {}
mock_provider "local" {}

variables {
  users_csv = "../data/users.csv"
}

run "pohrana_i_load_balancer" {
  command = plan

  # I2.5 — pohrana za svakog programera (2)
  assert {
    condition     = length(module.storage) == 2
    error_message = "Mora postojati pohrana za svakog programera (2)."
  }

  # I2.5 — Swift container (objektna) i Manila share (datotečna)
  assert {
    condition     = alltrue([for k, m in module.storage : can(regex("moodledata$", m.container_name)) && can(regex("backups$", m.share_name))])
    error_message = "Nedostaje Swift container 'moodledata' ili Manila share 'backups'."
  }

  # I2.5 — least-privilege: montiranje sharea samo s programerske mreže
  assert {
    condition     = alltrue([for k, m in module.storage : can(regex("^10\\.2[0-9]\\.0\\.0/24$", m.share_access_to))])
    error_message = "Pristup shareu mora biti ograničen na programersku mrežu (least-privilege)."
  }

  # I2.3 — Octavia LB za svakog programera, 2 člana (HA), bez floating IP-a
  assert {
    condition     = length(module.lb) == 2
    error_message = "Mora postojati LB za svakog programera (2)."
  }
  assert {
    condition     = alltrue([for k, m in module.lb : m.member_count == 2])
    error_message = "Backend pool mora imati 2 Moodle instance (HA)."
  }
  assert {
    condition     = alltrue([for k, m in module.lb : m.has_floating_ip == false])
    error_message = "Load balancer mora biti interni (bez floating IP-a)."
  }
}
