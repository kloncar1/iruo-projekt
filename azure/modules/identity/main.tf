# =============================================================================
# modules/identity/main.tf — IAM Azure (Entra ID + RBAC), least-privilege (I5)
#   - korisnici iz CSV-a (azuread_user)                                  (I5.2)
#   - grupe developers/leads + članstvo                                  (I5.2)
#   - custom role "vm-operator": samo start/stop/restart/read VM-ova     (I5.4)
#   - programer: role na VLASTITOM RG-u                                  (I5.5)
#   - voditelj: role na SVIM RG-ovima                                    (I5.6)
# =============================================================================
locals {
  all_users = merge(var.developers, var.leads)

  # Minimalna prava: upravljanje STANJEM VM-a, bez kreiranja/izmjene/brisanja
  vm_operator_actions = [
    "Microsoft.Compute/virtualMachines/read",
    "Microsoft.Compute/virtualMachines/start/action",
    "Microsoft.Compute/virtualMachines/restart/action",
    "Microsoft.Compute/virtualMachines/deallocate/action",
    "Microsoft.Compute/virtualMachines/powerOff/action",
    "Microsoft.Compute/virtualMachines/instanceView/read",
    "Microsoft.Resources/subscriptions/resourceGroups/read",
  ]

  # Voditelj dobiva role na svakom programerskom RG-u + na hub RG-u (svi VM-ovi)
  lead_scopes = { for pair in setproduct(keys(var.leads), concat(keys(var.dev_rg_ids), ["__hub__"])) :
    "${pair[0]}::${pair[1]}" => {
      lead_key = pair[0]
      rg_id    = pair[1] == "__hub__" ? var.hub_rg_id : var.dev_rg_ids[pair[1]]
    }
  }

  # Scope custom role definicije mora biti /subscriptions/... (ne resource group).
  # Gradimo ga iz poznatih vrijednosti -> valjan i poznat već u `plan` fazi.
  sub_scope = "/subscriptions/${var.subscription_id}"
  assignable_scopes = concat(
    [for k, n in var.dev_rg_names : "${local.sub_scope}/resourceGroups/${n}"],
    ["${local.sub_scope}/resourceGroups/${var.hub_rg_name}"],
  )
}

# --------------------------- Korisnici (Entra ID) ----------------------------
resource "random_password" "user" {
  for_each = local.all_users
  length   = 20
  special  = true
}

resource "azuread_user" "this" {
  for_each = local.all_users

  user_principal_name   = "${each.value.short}.${each.value.prezime}@${var.domain}"
  display_name          = "${each.value.ime} ${each.value.prezime}"
  mail_nickname         = "${each.value.short}.${each.value.prezime}"
  password              = random_password.user[each.key].result
  force_password_change = true
}

# ------------------------------- Grupe ---------------------------------------
resource "azuread_group" "developers" {
  display_name     = "techsprint-testing-developers"
  security_enabled = true
}

resource "azuread_group" "leads" {
  display_name     = "techsprint-testing-leads"
  security_enabled = true
}

resource "azuread_group_member" "dev" {
  for_each         = var.developers
  group_object_id  = azuread_group.developers.object_id
  member_object_id = azuread_user.this[each.key].object_id
}

resource "azuread_group_member" "lead" {
  for_each         = var.leads
  group_object_id  = azuread_group.leads.object_id
  member_object_id = azuread_user.this[each.key].object_id
}

# ----------------------- Custom RBAC role (least-privilege) ------------------
resource "azurerm_role_definition" "vm_operator" {
  name        = "techsprint-testing-vm-operator"
  scope       = local.sub_scope
  description = "Upravljanje stanjem VM-a (start/stop/restart/read); bez kreiranja, izmjene i brisanja."

  permissions {
    actions     = local.vm_operator_actions
    not_actions = []
  }

  assignable_scopes = local.assignable_scopes
}

# Programer: custom role na VLASTITOM RG-u (pristup samo svojim resursima)
resource "azurerm_role_assignment" "dev" {
  for_each           = var.developers
  scope              = var.dev_rg_ids[each.key]
  role_definition_id = azurerm_role_definition.vm_operator.role_definition_resource_id
  principal_id       = azuread_user.this[each.key].object_id
}

# Voditelj: custom role na SVIM RG-ovima (kontrola stanja svih VM-ova)
resource "azurerm_role_assignment" "lead" {
  for_each           = local.lead_scopes
  scope              = each.value.rg_id
  role_definition_id = azurerm_role_definition.vm_operator.role_definition_resource_id
  principal_id       = azuread_user.this[each.value.lead_key].object_id
}
