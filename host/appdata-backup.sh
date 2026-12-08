#!/bin/bash
# Backup danych wszystkich aplikacji do PBS. Kazdy katalog w tank/appdata = osobna grupa appdata-<nazwa>.
# Nowa aplikacja = zfs create tank/appdata/<nazwa> -> backup obejmuje ja sam. VMID nie ma znaczenia.
# Instalacja: /usr/local/sbin/appdata-backup.sh (chmod 700), konfiguracja: /etc/appdata-backup.conf

set -uo pipefail
source /etc/appdata-backup.conf   # PBS_REPOSITORY, PBS_FINGERPRINT, PBS_PASSWORD
export PBS_REPOSITORY PBS_FINGERPRINT PBS_PASSWORD

SNAP="bkp-$(date +%Y%m%d-%H%M%S)"
fail=0

for ds in $(zfs list -H -o name -d 1 tank/appdata | tail -n +2); do
  app=$(basename "$ds")
  mnt=$(zfs get -H -o value mountpoint "$ds")

  zfs snapshot "$ds@$SNAP" || { echo "BLAD snapshot: $app" >&2; fail=1; continue; }

  if proxmox-backup-client backup "$app.pxar:$mnt/.zfs/snapshot/$SNAP" --backup-id "appdata-$app"; then
    echo "OK: $app"
  else
    echo "BLAD backup: $app" >&2
    fail=1
  fi

  zfs destroy "$ds@$SNAP"
done

exit $fail
