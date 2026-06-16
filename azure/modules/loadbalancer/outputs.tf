# =============================================================================
# modules/loadbalancer/outputs.tf
# =============================================================================
output "lb_id" {
  description = "ID load balancera."
  value       = azurerm_lb.this.id
}

output "lb_name" {
  description = "Naziv load balancera."
  value       = azurerm_lb.this.name
}

output "lb_sku" {
  description = "SKU load balancera."
  value       = azurerm_lb.this.sku
}

output "lb_type" {
  description = "Odabrano rješenje (lb | agw)."
  value       = var.lb_type
}

output "member_count" {
  description = "Broj instanci u backend poolu (mora biti 2 za HA)."
  value       = length(var.backend_nic_ids)
}

output "probe_port" {
  description = "Port health probe."
  value       = azurerm_lb_probe.http.port
}

output "has_public_ip" {
  description = "Ima li LB javni IP (mora biti false - interni LB)."
  value       = false
}
