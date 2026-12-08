variable "pve_endpoint" {
  type = string
}

variable "pve_node" {
  type    = string
  default = "pve"
}

variable "pve_password" {
  type      = string
  sensitive = true
}

variable "state_passphrase" {
  type      = string
  sensitive = true
}
