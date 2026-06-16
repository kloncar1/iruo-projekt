# =============================================================================
# modules/identity/variables.tf — Keystone IAM (I3)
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

variable "prefix" {
  description = "Prefiks naziva (techsprint-testing)."
  type        = string
}

variable "member_role" {
  description = "Naziv Keystone role za programere (least-privilege)."
  type        = string
  default     = "member"
}
