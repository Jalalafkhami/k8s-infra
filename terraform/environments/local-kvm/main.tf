locals {
  domain         = "${var.cluster_name}.local"
  gateway        = cidrhost(var.network_cidr, 1)
  prefix_length  = tonumber(split("/", var.network_cidr)[1])
  ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))

  nodes = {
    for name, n in var.nodes : name => merge(n, {
      ip = cidrhost(var.network_cidr, n.host_number)
    })
  }
}

module "network" {
  source = "../../modules/network"

  name   = var.cluster_name
  cidr   = var.network_cidr
  domain = local.domain
}

module "storage" {
  source = "../../modules/storage"

  name           = var.cluster_name
  path           = var.pool_path
  base_image_url = var.base_image_url
}

module "vm" {
  source   = "../../modules/vm"
  for_each = local.nodes

  name           = each.key
  vcpu           = each.value.vcpu
  memory         = each.value.memory
  disk_gb        = each.value.disk_gb
  ip             = each.value.ip
  prefix_length  = local.prefix_length
  gateway        = local.gateway
  domain         = local.domain
  network_id     = module.network.id
  pool_name      = module.storage.pool_name
  base_volume_id = module.storage.base_volume_id
  ssh_user       = var.ssh_user
  ssh_public_key = local.ssh_public_key
}

# Ansible inventory generated from Terraform state
resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../../../ansible/inventory/hosts.yml"
  file_permission = "0644"

  content = templatefile("${path.module}/templates/inventory.yml.tftpl", {
    ssh_user             = var.ssh_user
    ssh_private_key_path = var.ssh_private_key_path
    masters              = { for k, n in local.nodes : k => n if n.role == "master" }
    workers              = { for k, n in local.nodes : k => n if n.role == "worker" }
  })

  depends_on = [module.vm]
}
