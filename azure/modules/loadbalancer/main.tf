# =============================================================================
# modules/loadbalancer/main.tf — interni Azure Load Balancer (Standard)
# Frontend je PRIVATAN (u aplikacijskom subnetu) -> nema javnog IP-a (izolacija).
# Backend pool = 2 Moodle instance (visoka dostupnost). (I4.3)
# =============================================================================
resource "azurerm_lb" "this" {
  name                = "lb-${var.name_prefix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                          = "feip"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_lb_backend_address_pool" "this" {
  loadbalancer_id = azurerm_lb.this.id
  name            = "bepool-${var.name_prefix}"
}

resource "azurerm_lb_probe" "http" {
  loadbalancer_id = azurerm_lb.this.id
  name            = "probe-http"
  protocol        = "Tcp"
  port            = 80
}

resource "azurerm_lb_rule" "http" {
  loadbalancer_id                = azurerm_lb.this.id
  name                           = "rule-http"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "feip"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.http.id
}

# Uvrštavanje Moodle NIC-eva u backend pool
resource "azurerm_network_interface_backend_address_pool_association" "this" {
  count                   = length(var.backend_nic_ids)
  network_interface_id    = var.backend_nic_ids[count.index]
  ip_configuration_name   = var.nic_ipconfig_name
  backend_address_pool_id = azurerm_lb_backend_address_pool.this.id
}
