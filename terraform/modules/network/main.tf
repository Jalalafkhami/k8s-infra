terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}

resource "libvirt_network" "this" {
  name      = var.name
  mode      = "nat"
  domain    = var.domain
  addresses = [var.cidr]
  autostart = true

  # VMs use static IPs configured through cloud-init
  dhcp {
    enabled = false
  }

  dns {
    enabled = true
  }
}
