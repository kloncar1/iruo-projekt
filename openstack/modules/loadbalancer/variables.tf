# =============================================================================
# modules/loadbalancer/variables.tf — Octavia LB ispred Moodle instanci (I2.3)
# =============================================================================
variable "name_prefix" {
  description = "Prefiks naziva."
  type        = string
}

variable "subnet_id" {
  description = "Subnet za VIP load balancera (programerska mreža; interni LB)."
  type        = string
}

variable "member_addresses" {
  description = "IP adrese Moodle instanci (članovi pool-a)."
  type        = list(string)
}
