# =============================================================================
# tests/network.tftest.hcl — jedinični test mrežnog sloja.
# Dokazuje ishode I1.4, I4.7, I4.8 i broj programera (I3.8/I5.8).
# Pokretanje:  terraform -chdir=azure test
# =============================================================================
mock_provider "azurerm" {}
mock_provider "azuread" {}
mock_provider "random" {}
mock_provider "tls" {}

variables {
  users_csv = "../data/users.csv"
}

run "mreza_izolacija_sigurnost_imenovanje" {
  command = plan

  # I3.8 / I5.8 / I4.8 — iz CSV-a (2 programera) nastaju 2 izolirane mreže
  assert {
    condition     = length(module.network) == 2
    error_message = "Očekujem točno 2 izolirane mreže (po jedna za svakog programera)."
  }

  # I1.4 — konvencija imenovanja primijenjena na VNet
  assert {
    condition     = alltrue([for k, m in module.network : can(regex("^vnet-techsprint-testing-dev-", m.vnet_name))])
    error_message = "Naziv VNeta ne prati konvenciju vnet-techsprint-testing-dev-<ime>."
  }

  # I4.7 — SSH na aplikacijski sloj dopušten ISKLJUČIVO iz jump subneta
  assert {
    condition     = alltrue([for k, m in module.network : m.ssh_source_prefix == "10.0.1.0/24"])
    error_message = "SSH mora biti dopušten samo iz jump (bastion) subneta 10.0.1.0/24."
  }

  # I4.8 — eksplicitna zabrana inbound prometa s Interneta na app sloju
  assert {
    condition     = alltrue([for k, m in module.network : m.deny_internet_source == "Internet"])
    error_message = "Mora postojati Deny pravilo za sav inbound s Interneta."
  }

  # I4.8 — izlaz na Internet ide kroz jump host (programerski VM nema javni IP)
  assert {
    condition     = alltrue([for k, m in module.network : m.default_route_next_hop == "10.0.1.4"])
    error_message = "Zadana ruta mora ići kroz jump host (egress preko jedinog javnog IP-a)."
  }
}
