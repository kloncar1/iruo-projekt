# =============================================================================
# locals.tf — parsiranje CSV-a, konvencija imenovanja, tagovi, adresiranje
# =============================================================================
locals {
  # --- Ulaz: CSV s točka-zarezom (ime;prezime;rola) ---
  # Zadatak koristi separator ';', a Terraformov csvdecode podržava samo ','.
  # Zato ručno parsiramo: izbacimo prazne retke i zaglavlje, pa dijelimo po ';'.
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

  # Stabilan indeks programera za dodjelu adresnih prostora
  dev_keys  = sort(keys(local.developers))
  dev_index = { for i, k in local.dev_keys : k => i }

  # --- Konvencija imenovanja (I1.4): <tip>-techsprint-testing-<rola>-<ime> ---
  prefix          = "techsprint-testing"
  hub_name_prefix = "${local.prefix}-hub"
  dev_name_prefix = { for k, u in local.developers : k => "${local.prefix}-dev-${u.short}" }

  # --- Adresiranje ---
  hub_address_space = "10.0.0.0/16"
  hub_jump_subnet   = "10.0.1.0/24" # jump host (jedini javni IP u okolini)
  hub_mgmt_subnet   = "10.0.2.0/24" # voditeljev (lead) VM
  jump_private_ip   = "10.0.1.4"    # statički IP jump hosta (egress + bastion)

  spoke = { for k, u in local.developers : k => {
    address_space = "10.${10 + local.dev_index[k]}.0.0/16"
    app_subnet    = "10.${10 + local.dev_index[k]}.1.0/24"
    name_prefix   = local.dev_name_prefix[k]
  } }

  # --- Obavezni tagovi (I1.5) ---
  common_tags = {
    project     = "techsprint"
    environment = "testing"
  }
}
