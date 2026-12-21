output "id" {
  value = libvirt_network.this.id
}

output "name" {
  value = libvirt_network.this.name
}

output "gateway" {
  value = cidrhost(var.cidr, 1)
}
