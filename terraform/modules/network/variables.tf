variable "name" {
  description = "Libvirt network name"
  type        = string
}

variable "cidr" {
  description = "Network CIDR (the .1 address becomes the gateway)"
  type        = string
}

variable "domain" {
  description = "DNS domain for the network"
  type        = string
}
