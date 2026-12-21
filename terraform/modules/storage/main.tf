terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}

resource "libvirt_pool" "this" {
  name = var.name
  type = "dir"
  path = var.path
}

# Downloaded once, every VM disk is a copy-on-write clone of it
resource "libvirt_volume" "base" {
  name   = "${var.name}-base.qcow2"
  pool   = libvirt_pool.this.name
  source = var.base_image_url
  format = "qcow2"
}
