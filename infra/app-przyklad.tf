# Przykladowy kontener. Kazda aplikacja = taki jeden blok.
# Podmiana wersji: zmien tag w image -> tofu apply -> nowy kontener, dane zostaja.
#
# Przed pierwszym apply, na hoscie:
#   zfs create tank/appdata/przyklad
#   mkdir /tank/appdata/przyklad/html
#   chown -R 100000:100000 /tank/appdata/przyklad

module "przyklad" {
  source = "./modules/lxc-app"

  node    = var.pve_node
  name    = "przyklad"
  vm_id   = 200
  image   = "docker.io/library/nginx:1.27-alpine"
  ip      = "10.0.0.200/24"
  gateway = "10.0.0.1"

  # podkatalog w /tank/appdata/przyklad => sciezka w kontenerze
  mounts = {
    "html" = "/usr/share/nginx/html"
  }

  # konfiguracja aplikacji
  env = {
    TZ = "Europe/Warsaw"
  }
}
