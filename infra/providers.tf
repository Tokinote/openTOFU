provider "proxmox" {
  endpoint = var.pve_endpoint
  username = "root@pam" # mount pointy z hosta moze ustawic tylko root@pam
  password = var.pve_password
  insecure = true # certyfikat self-signed; z certyfikatem z firmowego CA ustaw false
}
