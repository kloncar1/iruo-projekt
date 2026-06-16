# =============================================================================
# modules/storage/outputs.tf
# =============================================================================
output "container_name" {
  description = "Naziv Swift containera (objektna pohrana)."
  value       = openstack_objectstorage_container_v1.moodle.name
}

output "share_name" {
  description = "Naziv Manila sharea (datotečna pohrana)."
  value       = openstack_sharedfilesystem_share_v2.backups.name
}

output "share_access_to" {
  description = "Dozvoljeni izvor montiranja sharea (least-privilege; mora biti dev mreža)."
  value       = openstack_sharedfilesystem_share_access_v2.backups.access_to
}

output "share_access_level" {
  description = "Razina pristupa shareu."
  value       = openstack_sharedfilesystem_share_access_v2.backups.access_level
}
