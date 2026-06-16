# =============================================================================
# modules/storage/main.tf — pohrana po programeru (I2.5)
#   - Swift container (objektna pohrana za Moodle datoteke)
#   - Manila share (datotečna pohrana za sigurnosne kopije)
#   - pristup shareu ograničen na programerску mrežu (least-privilege)
# =============================================================================

# Objektna pohrana (Swift)
resource "openstack_objectstorage_container_v1" "moodle" {
  name         = "${var.name_prefix}-${var.container_name}"
  content_type = "application/octet-stream"
  metadata     = var.metadata
}

# Datotečna pohrana (Manila)
resource "openstack_sharedfilesystem_share_v2" "backups" {
  name        = "${var.name_prefix}-${var.share_name}"
  description = "Sigurnosne kopije Moodlea (${var.name_prefix})"
  share_proto = "NFS"
  size        = var.share_size
}

# Least-privilege: pravo montiranja sharea samo s programerske mreže
resource "openstack_sharedfilesystem_share_access_v2" "backups" {
  share_id     = openstack_sharedfilesystem_share_v2.backups.id
  access_type  = "ip"
  access_to    = var.subnet_cidr
  access_level = "rw"
}
