# =============================================================================
# modules/network/variables.tf — ulazi spoke (programerske) mreže
# =============================================================================
variable "name_prefix" {
  description = "Prefiks naziva resursa, npr. techsprint-testing-dev-luka."
  type        = string
}

variable "location" {
  description = "Azure regija."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group programera u koji se postavlja mreža."
  type        = string
}

variable "address_space" {
  description = "Adresni prostor spoke VNeta (npr. 10.10.0.0/16)."
  type        = string
}

variable "app_subnet_cidr" {
  description = "CIDR aplikacijskog (Moodle) subneta."
  type        = string
}

variable "hub_vnet_id" {
  description = "ID hub VNeta za peering."
  type        = string
}

variable "hub_vnet_name" {
  description = "Naziv hub VNeta (za reverznu peering vezu)."
  type        = string
}

variable "hub_resource_group" {
  description = "Resource group hub mreže."
  type        = string
}

variable "jump_subnet_cidr" {
  description = "CIDR jump (bastion) subneta; jedini izvor dozvoljenog SSH-a."
  type        = string
}

variable "jump_private_ip" {
  description = "Privatni IP jump hosta; sljedeći skok za izlaz na Internet."
  type        = string
}

variable "tags" {
  description = "Zajednički tagovi resursa."
  type        = map(string)
}
