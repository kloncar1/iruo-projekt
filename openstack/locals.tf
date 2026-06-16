# =============================================================================
# locals.tf — parsiranje CSV-a, konvencija imenovanja, tagovi/metadata
# (ista logika kao u Azure okolini radi dosljednosti)
# =============================================================================
locals {
  # CSV s točka-zarezom (ime;prezime;rola); csvdecode podržava samo zarez.
  csv_lines = [for l in split("\n", file(var.users_csv)) : trimspace(l) if trimspace(l) != ""]
  csv_rows  = [for l in slice(local.csv_lines, 1, length(local.csv_lines)) : split(";", l)]

  users = { for cols in local.csv_rows :
    "${lower(trimspace(cols[0]))}.${lower(trimspace(cols[1]))}" => {
      ime     = lower(trimspace(cols[0]))
      prezime = lower(trimspace(cols[1]))
      rola    = lower(trimspace(cols[2]))
      short   = lower(trimspace(cols[0]))
    }
  }

  developers = { for k, u in local.users : k => u if u.rola == "developer" }
  leads      = { for k, u in local.users : k => u if u.rola == "devops_lead" }

  dev_keys  = sort(keys(local.developers))
  dev_index = { for i, k in local.dev_keys : k => i }

  # Konvencija imenovanja (I1.4)
  prefix = "techsprint-testing"

  # Adresiranje po programeru
  dev_subnet_cidr = { for k, u in local.developers : k => "10.${20 + local.dev_index[k]}.0.0/24" }

  # Upravljačka (hub) mreža: jump host + voditeljev VM
  mgmt_cidr = "10.0.0.0/24"

  # Obavezni tagovi (I1.5) — OpenStack: lista stringova i/ili metadata mapa
  common_tags = ["project=techsprint", "environment=testing"]
  common_metadata = {
    project     = "techsprint"
    environment = "testing"
  }
}
