# =============================================================================
# modules/identity/main.tf — Keystone projekti/korisnici/grupe/role (I3)
#   - projekt (tenant) po programeru + zajednički hub projekt   (I3.7 izolacija)
#   - korisnici iz CSV-a                                        (I3.4)
#   - grupe developers/leads                                    (I3.4)
#   - programer: member role na VLASTITOM projektu             (I3.5)
#   - voditelj: member role na SVIM projektima                 (I3.6)
# =============================================================================
locals {
  all_users = merge(var.developers, var.leads)

  # Voditelj dobiva role na svakom programerskom projektu + na hub projektu
  lead_pairs = { for p in setproduct(keys(var.leads), concat(keys(var.developers), ["__hub__"])) :
    "${p[0]}::${p[1]}" => {
      lead_key = p[0]
      proj_key = p[1]
    }
  }
}

# Uloga (member) — least-privilege; dohvaća se iz Keystonea
data "openstack_identity_role_v3" "member" {
  name = var.member_role
}

# --------------------------- Projekti (tenanti) ------------------------------
resource "openstack_identity_project_v3" "dev" {
  for_each    = var.developers
  name        = "${var.prefix}-dev-${each.value.short}"
  description = "Izolirani projekt programera ${each.value.ime} ${each.value.prezime}"
  tags        = ["project=techsprint", "environment=testing"]
}

resource "openstack_identity_project_v3" "hub" {
  name        = "${var.prefix}-hub"
  description = "Zajednički projekt (jump host + voditeljev VM)"
  tags        = ["project=techsprint", "environment=testing"]
}

# ------------------------------- Korisnici -----------------------------------
resource "openstack_identity_user_v3" "this" {
  for_each    = local.all_users
  name        = "${each.value.short}.${each.value.prezime}"
  description = "${each.value.ime} ${each.value.prezime} (${each.value.rola})"

  # Programerima je zadani projekt njihov vlastiti
  default_project_id = contains(keys(var.developers), each.key) ? openstack_identity_project_v3.dev[each.key].id : openstack_identity_project_v3.hub.id
}

# ------------------------------- Grupe ---------------------------------------
resource "openstack_identity_group_v3" "developers" {
  name        = "${var.prefix}-developers"
  description = "Grupa programera"
}

resource "openstack_identity_group_v3" "leads" {
  name        = "${var.prefix}-leads"
  description = "Grupa voditelja"
}

# Grupe dobivaju member role na hub projektu (logičko grupiranje)
resource "openstack_identity_role_assignment_v3" "group_dev" {
  group_id   = openstack_identity_group_v3.developers.id
  project_id = openstack_identity_project_v3.hub.id
  role_id    = data.openstack_identity_role_v3.member.id
}

# ----------------------- Role dodjele (least-privilege) ----------------------
# Programer: member role SAMO na vlastitom projektu (pristup samo svom)
resource "openstack_identity_role_assignment_v3" "dev" {
  for_each   = var.developers
  user_id    = openstack_identity_user_v3.this[each.key].id
  project_id = openstack_identity_project_v3.dev[each.key].id
  role_id    = data.openstack_identity_role_v3.member.id
}

# Voditelj: member role na SVIM projektima (kontrola svih VM-ova)
resource "openstack_identity_role_assignment_v3" "lead" {
  for_each   = local.lead_pairs
  user_id    = openstack_identity_user_v3.this[each.value.lead_key].id
  project_id = each.value.proj_key == "__hub__" ? openstack_identity_project_v3.hub.id : openstack_identity_project_v3.dev[each.value.proj_key].id
  role_id    = data.openstack_identity_role_v3.member.id
}
