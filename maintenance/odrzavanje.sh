#!/usr/bin/env bash
set -u
LOG=~/.local/state/odrzavanje-$(date +%F).log
mkdir -p ~/.local/state
exec > >(tee "$LOG") 2>&1
korak() { printf '\n==== %s ====\n' "$1"; }

sudo -n true 2>/dev/null || sudo -v || exit 1

korak "apt update"
sudo apt-get update
korak "apt full-upgrade"
sudo DEBIAN_FRONTEND=noninteractive apt-get -y full-upgrade
korak "apt autoremove + clean"
sudo apt-get -y autoremove --purge
sudo apt-get -y autoclean
korak "rc konfiguracije"
RC=$(dpkg -l | awk '/^rc/{print $2}')
[ -n "$RC" ] && sudo apt-get -y purge $RC || echo nema

korak "snap refresh"
sudo snap refresh
korak "stare snap revizije"
snap list --all | awk '/disabled/{print $1, $3}' | while read -r n r; do sudo snap remove "$n" --revision="$r"; done

korak "flatpak"
if command -v flatpak >/dev/null; then flatpak update -y; flatpak uninstall --unused -y; fi

korak "firmware (fwupd)"
fwupdmgr refresh --force || true
fwupdmgr get-updates || true

korak "journal"
sudo journalctl --vacuum-size=300M

korak "docker"
docker system df
docker image prune -f
docker builder prune -f --filter until=168h

korak "keš korisnika"
du -sh ~/.cache 2>/dev/null
find ~/.cache/thumbnails -type f -atime +30 -delete 2>/dev/null

korak "NVMe zdravlje"
sudo nvme smart-log /dev/nvme0 2>/dev/null | grep -Ei 'critical_warning|percentage_used|media_errors|temperature' || sudo smartctl -H /dev/nvme0 2>/dev/null

korak "disk"
df -h / /home 2>/dev/null | sort -u

korak "neuspele usluge"
systemctl --failed --no-pager
systemctl --user --failed --no-pager

korak "restart potreban?"
[ -f /var/run/reboot-required ] && cat /var/run/reboot-required /var/run/reboot-required.pkgs 2>/dev/null || echo ne

echo; echo "GOTOVO — log: $LOG"
