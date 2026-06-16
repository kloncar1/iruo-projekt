# =============================================================================
# variables.tf — ulazne varijable OpenStack okoline
# =============================================================================
variable "users_csv" {
  description = "Putanja do CSV datoteke s korisnicima (format: ime;prezime;rola)."
  type        = string
  default     = "../data/users.csv"
}

variable "region" {
  description = "OpenStack regija."
  type        = string
  default     = "RegionOne"
}

variable "flavor_vcpus" {
  description = "Broj vCPU-a flavora (zahtjev: 2)."
  type        = number
  default     = 2
}

variable "flavor_ram_mb" {
  description = "RAM flavora u MB (zahtjev: 4096 = 4 GB)."
  type        = number
  default     = 4096
}

variable "image_name" {
  description = "Naziv OS slike (Rocky Linux 9)."
  type        = string
  default     = "Rocky-9"
}

variable "external_network_name" {
  description = "Naziv vanjske mreže za floating IP (jump host)."
  type        = string
  default     = "public"
}

variable "admin_ssh_source" {
  description = "CIDR s kojeg je dozvoljen SSH na jump host. Suziti na IP administratora."
  type        = string
  default     = "203.0.113.0/24"

  validation {
    condition     = var.admin_ssh_source != "0.0.0.0/0"
    error_message = "SSH na bastion ne smije biti otvoren prema 0.0.0.0/0 (least-privilege)."
  }
}
