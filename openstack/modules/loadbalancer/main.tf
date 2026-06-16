# =============================================================================
# modules/loadbalancer/main.tf — Octavia load balancer (interni)
# VIP je u programerskoj mreži -> nema floating IP-a (izolacija). (I2.3)
# Backend pool = 2 Moodle instance (visoka dostupnost).
# =============================================================================
resource "openstack_lb_loadbalancer_v2" "this" {
  name          = "lb-${var.name_prefix}"
  vip_subnet_id = var.subnet_id
}

resource "openstack_lb_listener_v2" "http" {
  name            = "listener-${var.name_prefix}"
  protocol        = "HTTP"
  protocol_port   = 80
  loadbalancer_id = openstack_lb_loadbalancer_v2.this.id
}

resource "openstack_lb_pool_v2" "this" {
  name        = "pool-${var.name_prefix}"
  protocol    = "HTTP"
  lb_method   = "ROUND_ROBIN"
  listener_id = openstack_lb_listener_v2.http.id
}

resource "openstack_lb_member_v2" "this" {
  count         = length(var.member_addresses)
  name          = "member-${var.name_prefix}-${format("%02d", count.index + 1)}"
  pool_id       = openstack_lb_pool_v2.this.id
  address       = var.member_addresses[count.index]
  protocol_port = 80
  subnet_id     = var.subnet_id
}

resource "openstack_lb_monitor_v2" "http" {
  name        = "monitor-${var.name_prefix}"
  pool_id     = openstack_lb_pool_v2.this.id
  type        = "HTTP"
  delay       = 10
  timeout     = 5
  max_retries = 3
}
