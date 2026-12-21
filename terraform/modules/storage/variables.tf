variable "name" {
  description = "Storage pool name"
  type        = string
}

variable "path" {
  description = "Directory on the host used by the pool"
  type        = string
}

variable "base_image_url" {
  description = "URL (or local path) of the qcow2 cloud image"
  type        = string
}
