terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}

resource "libvirt_volume" "disk" {
  name           = "${var.name}.qcow2"
  pool           = var.pool_name
  base_volume_id = var.base_volume_id
  size           = var.disk_gb * 1024 * 1024 * 1024
}

resource "libvirt_cloudinit_disk" "init" {
  name = "${var.name}-init.iso"
  pool = var.pool_name

  user_data = templatefile("${path.module}/templates/user-data.yaml.tftpl", {
    hostname       = var.name
    domain         = var.domain
    ssh_user       = var.ssh_user
    ssh_public_key = var.ssh_public_key
  })

  network_config = templatefile("${path.module}/templates/network-config.yaml.tftpl", {
    ip            = var.ip
    prefix_length = var.prefix_length
    gateway       = var.gateway
  })
}

resource "libvirt_domain" "this" {
  name       = var.name
  memory     = var.memory
  vcpu       = var.vcpu
  qemu_agent = true
  autostart  = false
  cloudinit  = libvirt_cloudinit_disk.init.id

  cpu {
    mode = "host-passthrough"
  }

  network_interface {
    network_id     = var.network_id
    hostname       = var.name
    wait_for_lease = false
  }

  disk {
    volume_id = libvirt_volume.disk.id
  }

  console {
    type        = "pty"
    target_port = "0"
    target_type = "serial"
  }

  graphics {
    type        = "spice"
    listen_type = "address"
    autoport    = true
  }
}
