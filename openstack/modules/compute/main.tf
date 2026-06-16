# =============================================================================
# modules/compute/main.tf — Nova instance + Cinder volumeni
#   - boot-from-volume (OS disk kao Cinder volumen) + data volumen = 2 diska (I2.4)
#   - floating IP samo za jump host (jedini javni pristup)            (I2.7)
#   - metadata tagovi project/environment                            (I1.5)
# =============================================================================

# Data volumen po instanci (uz boot volumen = 2 diska po instanci)
resource "openstack_blockstorage_volume_v3" "data" {
  count    = var.instance_count
  name     = "vol-${var.name_prefix}-${format("%02d", count.index + 1)}-data"
  size     = var.data_volume_size
  metadata = var.metadata
}

resource "openstack_compute_instance_v2" "this" {
  count           = var.instance_count
  name            = "vm-${var.name_prefix}-${format("%02d", count.index + 1)}"
  flavor_id       = var.flavor_id
  key_pair        = var.key_pair_name
  security_groups = var.security_group_names
  metadata        = merge(var.metadata, { role = var.role })
  user_data = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    install_moodle = var.install_moodle
    moodle_url     = var.moodle_version_url
  })

  # OS disk kao Cinder boot volumen (perzistentan)
  block_device {
    uuid                  = var.image_id
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = var.root_volume_size
    boot_index            = 0
    delete_on_termination = true
  }

  dynamic "network" {
    for_each = var.network_ids
    content {
      uuid = network.value
    }
  }
}

# Pričvršćivanje data volumena
resource "openstack_compute_volume_attach_v2" "data" {
  count       = var.instance_count
  instance_id = openstack_compute_instance_v2.this[count.index].id
  volume_id   = openstack_blockstorage_volume_v3.data[count.index].id
}

# Floating IP samo kad je traženo (jump host = jedini javni pristup).
# Asocijacija na port jump hosta izvodi se pri deployu
# (openstack_networking_floatingip_associate_v2 nad portom instance).
resource "openstack_networking_floatingip_v2" "this" {
  count       = var.create_floating_ip ? var.instance_count : 0
  pool        = var.external_network_name
  description = "Floating IP za ${var.name_prefix} (jedini javni pristup okolini)"
}
