# =============================================================================
# modules/compute/outputs.tf
# =============================================================================
output "vm_ids" {
  description = "ID-evi kreiranih VM-ova."
  value       = azurerm_linux_virtual_machine.this[*].id
}

output "vm_names" {
  description = "Nazivi VM-ova."
  value       = azurerm_linux_virtual_machine.this[*].name
}

output "vm_sizes" {
  description = "Veličine VM-ova (za provjeru 2 vCPU / 4 GB)."
  value       = azurerm_linux_virtual_machine.this[*].size
}

output "nic_ids" {
  description = "ID-evi mrežnih kartica."
  value       = azurerm_network_interface.this[*].id
}

output "private_ips" {
  description = "Privatni IP-evi VM-ova."
  value       = azurerm_network_interface.this[*].private_ip_address
}

output "public_ip_ids" {
  description = "ID-evi javnih IP-eva (prazno za sve osim jump hosta)."
  value       = azurerm_public_ip.this[*].id
}

output "data_disk_ids" {
  description = "ID-evi data diskova."
  value       = azurerm_managed_disk.data[*].id
}
