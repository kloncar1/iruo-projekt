# =============================================================================
# modules/identity/variables.tf — Entra ID korisnici/grupe + RBAC (I5)
# =============================================================================
variable "developers" {
  description = "Mapa programera (ključ ime.prezime)."
  type = map(object({
    ime     = string
    prezime = string
    rola    = string
    short   = string
  }))
}

variable "leads" {
  description = "Mapa voditelja (devops_lead)."
  type = map(object({
    ime     = string
    prezime = string
    rola    = string
    short   = string
  }))
}

variable "dev_rg_ids" {
  description = "Mapa ID-eva resource grupa po programeru (ključ ime.prezime)."
  type        = map(string)
}

variable "hub_rg_id" {
  description = "ID hub resource grupe (jump host + voditeljev VM)."
  type        = string
}

variable "subscription_id" {
  description = "Azure Subscription ID (scope custom role definicije). Test koristi nula-GUID."
  type        = string
}

variable "dev_rg_names" {
  description = "Mapa naziva resource grupa po programeru (za izgradnju assignable scope-ova)."
  type        = map(string)
}

variable "hub_rg_name" {
  description = "Naziv hub resource grupe."
  type        = string
}

variable "domain" {
  description = "Entra ID domena za UPN korisnika."
  type        = string
  default     = "techsprintlab.onmicrosoft.com"
}
