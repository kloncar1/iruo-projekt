# =============================================================================
# modules/network/variables.tf — izolirana Neutron mreža programera (I2)
# =============================================================================
variable "name_prefix" {
  description = "Prefiks naziva, npr. techsprint-testing-dev-luka."
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR programerskog subneta."
  type        = string
}

variable "external_network_id" {
  description = "ID vanjske mreže (za router/SNAT izlaz na Internet)."
  type        = string
}

variable "mgmt_cidr" {
  description = "CIDR upravljačke mreže; jedini izvor dozvoljenog SSH-a (preko jump hosta)."
  type        = string
}

variable "tags" {
  description = "Tagovi resursa (lista stringova)."
  type        = list(string)
}
