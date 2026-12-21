output "pool_name" {
  value = libvirt_pool.this.name
}

output "base_volume_id" {
  value = libvirt_volume.base.id
}
