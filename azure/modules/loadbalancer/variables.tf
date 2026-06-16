# =============================================================================
# modules/loadbalancer/variables.tf — interni Azure Load Balancer za Moodle (HA)
# =============================================================================
variable "name_prefix" {
  description = "Prefiks naziva, npr. techsprint-testing-dev-luka."
  type        = string
}

variable "location" {
  description = "Azure regija."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group programera."
  type        = string
}

variable "subnet_id" {
  description = "Subnet za privatni frontend LB-a (aplikacijski subnet)."
  type        = string
}

variable "backend_nic_ids" {
  description = "ID-evi NIC-eva Moodle instanci koje ulaze u backend pool."
  type        = list(string)
}

variable "nic_ipconfig_name" {
  description = "Naziv ip_configuration na NIC-u (mora odgovarati compute modulu)."
  type        = string
  default     = "ipconfig"
}

variable "lb_type" {
  description = "Odabrano rješenje: 'lb' (Azure LB) ili 'agw' (App Gateway, vidi usporedbu u dokumentu)."
  type        = string
  default     = "lb"
}

variable "tags" {
  description = "Zajednički tagovi."
  type        = map(string)
}
