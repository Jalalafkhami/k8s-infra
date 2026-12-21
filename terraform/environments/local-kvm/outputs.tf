output "nodes" {
  description = "Node name => role and IP"
  value = {
    for name, n in local.nodes : name => {
      role = n.role
      ip   = n.ip
    }
  }
}

output "ssh_commands" {
  value = {
    for name, n in local.nodes : name => "ssh -i ${var.ssh_private_key_path} ${var.ssh_user}@${n.ip}"
  }
}

output "ansible_inventory_path" {
  value = abspath(local_file.ansible_inventory.filename)
}
