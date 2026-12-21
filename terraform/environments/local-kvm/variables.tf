variable "libvirt_uri" {
  description = "Libvirt connection URI"
  type        = string
  default     = "qemu:///system"
}

variable "cluster_name" {
  description = "Used as prefix for network, pool and DNS domain"
  type        = string
  default     = "k8s-lab"
}

variable "network_cidr" {
  type    = string
  default = "192.168.100.0/24"
}

variable "pool_path" {
  description = "Host directory for the libvirt storage pool"
  type        = string
  default     = "/var/lib/libvirt/images/k8s-lab"
}

variable "base_image_url" {
  description = "Ubuntu cloud image (qcow2)"
  type        = string
  default     = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
}

variable "ssh_user" {
  type    = string
  default = "ubuntu"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/k8s-lab.pub"
}

variable "ssh_private_key_path" {
  type    = string
  default = "~/.ssh/k8s-lab"
}

variable "nodes" {
  description = "Cluster nodes. memory in MiB, host_number = last part of the IP inside network_cidr"
  type = map(object({
    role        = string
    vcpu        = number
    memory      = number
    disk_gb     = number
    host_number = number
  }))

  default = {
    "k8s-master-1" = { role = "master", vcpu = 2, memory = 4096, disk_gb = 30, host_number = 10 }
    "k8s-worker-1" = { role = "worker", vcpu = 2, memory = 3072, disk_gb = 30, host_number = 21 }
    "k8s-worker-2" = { role = "worker", vcpu = 2, memory = 3072, disk_gb = 30, host_number = 22 }
  }

  validation {
    condition     = alltrue([for n in values(var.nodes) : contains(["master", "worker"], n.role)])
    error_message = "role must be either \"master\" or \"worker\"."
  }
}
