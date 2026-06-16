# =============================================================================
# modules/network/outputs.tf — izlazi (koriste se u drugim modulima i testovima)
# =============================================================================
output "vnet_id" {
  description = "ID spoke VNeta."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Naziv spoke VNeta."
  value       = azurerm_virtual_network.this.name
}

output "app_subnet_id" {
  description = "ID aplikacijskog (Moodle) subneta."
  value       = azurerm_subnet.app.id
}

output "app_asg_id" {
  description = "ID Application Security Group za Moodle instance."
  value       = azurerm_application_security_group.app.id
}

output "nsg_id" {
  description = "ID NSG-a aplikacijskog subneta."
  value       = azurerm_network_security_group.app.id
}

# --- izlazi za testove (asercije) ---
output "ssh_source_prefix" {
  description = "Izvor s kojeg je dopušten SSH (mora biti jump subnet)."
  value       = azurerm_network_security_rule.allow_ssh_from_jump.source_address_prefix
}

output "deny_internet_source" {
  description = "Izvor zabrane inbound prometa (mora biti Internet)."
  value       = azurerm_network_security_rule.deny_internet_inbound.source_address_prefix
}

output "default_route_next_hop" {
  description = "Sljedeći skok zadane rute (mora biti privatni IP jump hosta)."
  value       = azurerm_route.default_via_jump.next_hop_in_ip_address
}
