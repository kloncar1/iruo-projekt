# =============================================================================
# outputs.tf — izlazi korisni za provjeru i testove
# =============================================================================
output "developers" {
  description = "Ključevi programera učitanih iz CSV-a."
  value       = keys(local.developers)
}

output "leads" {
  description = "Ključevi voditelja (devops_lead) iz CSV-a."
  value       = keys(local.leads)
}

output "hub_vnet_id" {
  description = "ID središnje (hub) virtualne mreže."
  value       = azurerm_virtual_network.hub.id
}

output "developer_vnets" {
  description = "Naziv izolirane VNet mreže po programeru."
  value       = { for k, m in module.network : k => m.vnet_name }
}
