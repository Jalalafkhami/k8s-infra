variable "name" {
  description = "VM / hostname"
  type        = string
}

variable "vcpu" {
  type = number
}

variable "memory" {
  description = "RAM in MiB"
  type        = number
}

variable "disk_gb" {
  description = "Root disk size in GiB"
  type        = number
}

variable "ip" {
  description = "Static IPv4 address"
  type        = string
}

variable "prefix_length" {
  type = number
}

variable "gateway" {
  type = string
}

variable "domain" {
  type = string
}

variable "network_id" {
  type = string
}

variable "pool_name" {
  type = string
}

variable "base_volume_id" {
  type = string
}

variable "ssh_user" {
  type = string
}

variable "ssh_public_key" {
  type = string
}
