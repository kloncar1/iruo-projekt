# =============================================================================
# variables.tf — ulazne varijable Azure okoline
# =============================================================================
variable "users_csv" {
  description = "Putanja do CSV datoteke s korisnicima (format: ime;prezime;rola)."
  type        = string
  default     = "../data/users.csv"
}

variable "location" {
  description = "Azure regija u koju se postavlja okolina."
  type        = string
  default     = "westeurope"
}

variable "subscription_id" {
  description = "Azure Subscription ID. Potreban samo za stvarni plan/apply; test ga ne koristi."
  type        = string
  default     = null
}

variable "vm_size" {
  description = "Veličina VM-a za Moodle i jump host. Zahtjev zadatka: 2 vCPU / 4 GB."
  type        = string
  default     = "Standard_B2s"

  validation {
    condition     = contains(["Standard_B2s", "Standard_D2s_v3"], var.vm_size)
    error_message = "Dozvoljene veličine: Standard_B2s ili Standard_D2s_v3 (obje 2 vCPU / 4 GB)."
  }
}

variable "lb_type" {
  description = "Tip load balancera: 'lb' (Azure Load Balancer) ili 'agw' (Application Gateway)."
  type        = string
  default     = "lb"

  validation {
    condition     = contains(["lb", "agw"], var.lb_type)
    error_message = "lb_type mora biti 'lb' ili 'agw'."
  }
}

variable "admin_username" {
  description = "Administratorski korisnik na VM-ovima."
  type        = string
  default     = "azureadmin"
}

variable "admin_ssh_source" {
  description = "Izvorni CIDR s kojeg je dozvoljen SSH na jump host (bastion). OBAVEZNO postaviti na javni IP administratora; default je RFC 5737 dokumentacijski raspon (nije otvoren prema svijetu)."
  type        = string
  default     = "203.0.113.0/24"

  validation {
    condition     = var.admin_ssh_source != "0.0.0.0/0"
    error_message = "SSH na bastion ne smije biti otvoren prema 0.0.0.0/0 (least-privilege)."
  }
}
