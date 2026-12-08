# Jeden kontener LXC z obrazu OCI. Dane z hosta: /tank/appdata/<name>/...
# Nazwy zasobow i atrybutow sprawdz z dokumentacja swojej wersji providera bpg.

terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}

resource "proxmox_virtual_environment_oci_image" "this" {
  node_name    = var.node
  datastore_id = "local"
  reference    = var.image
  file_name    = "${var.name}_${replace(replace(var.image, "/", "_"), ":", "_")}.tar"
}

resource "proxmox_virtual_environment_container" "this" {
  node_name     = var.node
  vm_id         = var.vm_id
  unprivileged  = true
  start_on_boot = true
  started       = true

  operating_system {
    template_file_id = proxmox_virtual_environment_oci_image.this.id
  }

  cpu {
    cores = var.cores
  }

  memory {
    dedicated = var.memory
  }

  disk {
    datastore_id = "local-zfs"
    size         = var.disk_size
  }

  initialization {
    hostname = var.name
    ip_config {
      ipv4 {
        address = var.ip
        gateway = var.gateway
      }
    }
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  dynamic "mount_point" {
    for_each = var.mounts
    content {
      volume = "/tank/appdata/${var.name}/${mount_point.key}"
      path   = mount_point.value
    }
  }

  environment_variables = var.env
}
