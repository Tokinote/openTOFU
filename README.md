# Szkielet: LXC na Proxmoxie z OpenTofu + backup danych

**Zasada:** konfiguracja aplikacji jest w OpenTofu (git), dane leza w `/tank/appdata/<nazwa>` i ida do backupu.
Kontener mozna w kazdej chwili wyrzucic i postawic od nowa. Backup nie zalezy od VMID.

```
szkielet/
├── README.md
├── .gitignore
├── infra/                          # tu robisz: tofu init / plan / apply
│   ├── versions.tf                 # provider bpg + szyfrowanie stanu
│   ├── providers.tf                # polaczenie z Proxmoxem
│   ├── variables.tf
│   ├── terraform.tfvars            # adres Proxmoxa (w gicie)
│   ├── secrets.auto.tfvars.example # wzor hasla -> secrets.auto.tfvars (poza gitem)
│   ├── app-przyklad.tf             # przykladowy kontener - kazda aplikacja to taki plik
│   └── modules/lxc-app/            # jak postawic kontener z obrazu OCI z danymi z hosta
└── host/                           # na hosta Proxmoxa
    ├── appdata-backup.sh           # backup tank/appdata -> PBS
    ├── appdata-backup.conf.example
    ├── appdata-backup.service
    └── appdata-backup.timer
```

## Start

Na hoscie Proxmoxa (raz):
```bash
zfs create tank/appdata
install -m 700 host/appdata-backup.sh /usr/local/sbin/
install -m 600 host/appdata-backup.conf.example /etc/appdata-backup.conf   # i uzupelnij
cp host/appdata-backup.service host/appdata-backup.timer /etc/systemd/system/
systemctl daemon-reload && systemctl enable --now appdata-backup.timer
```

Na swoim komputerze:
```bash
cd infra
cp secrets.auto.tfvars.example secrets.auto.tfvars   # wpisz haslo root@pam
export TF_VAR_state_passphrase='dlugie-haslo-do-stanu'
tofu init
tofu plan
tofu apply
```

## Nowa aplikacja

1. Na hoscie: `zfs create tank/appdata/<nazwa>`, podkatalogi, `chown -R 100000:100000 /tank/appdata/<nazwa>`.
2. Skopiuj `app-przyklad.tf` jako `app-<nazwa>.tf`, zmien nazwe, VMID, obraz, IP, mounty, env.
3. `tofu plan`, `tofu apply`.

Backup obejmie ja sam przy najblizszym przebiegu.

## Aktualizacja aplikacji

Zmien tag w `image`, potem `tofu apply`. Kontener powstaje od nowa, dane zostaja.

## Do sprawdzenia przed pierwszym uzyciem

- [ ] PVE 9.1+ (kontenery z obrazow OCI, na razie tech preview).
- [ ] Nazwy zasobow i atrybutow w Twojej wersji providera bpg (`tofu validate`).
- [ ] Storage `local` (obrazy) i `local-zfs` (dyski) - zmien w module, jesli u Ciebie inne.
- [ ] Plik `infra/terraform.tfstate` (stan) skopiuj po kazdym apply w bezpieczne miejsce.
