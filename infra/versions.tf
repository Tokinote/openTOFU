terraform {
  required_version = ">= 1.8.0"

  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }

  # Stan zapisuje sie lokalnie w infra/terraform.tfstate (poza gitem).
  # Jest zaszyfrowany, bo zawiera hasla. Haslo: export TF_VAR_state_passphrase='...'
  encryption {
    key_provider "pbkdf2" "main" {
      passphrase = var.state_passphrase
    }
    method "aes_gcm" "main" {
      keys = key_provider.pbkdf2.main
    }
    state {
      method = method.aes_gcm.main
    }
  }
}
