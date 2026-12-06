#!/usr/bin/env bash
#DOC: Fix slow boot (NFS mount), software GL, and a full root disk
set -euo pipefail

fstab="${FSTAB:-/etc/fstab}"
old="_netdev,auto,rsize=32768,wsize=32768"
new="_netdev,noauto,x-systemd.automount,x-systemd.mount-timeout=10,nofail,rsize=32768,wsize=32768"

# NFS share: mount on first access, never block boot
if grep -q "$old" "$fstab"; then
  sudo cp -n "$fstab" "$fstab.orig"
  sudo sed -i "s/$old/$new/" "$fstab"
  sudo systemctl daemon-reload
  echo "fstab: NFS mount is now on-demand with a 10 s timeout"
else
  echo "fstab: NFS options not found, left unchanged"
fi

# Hardware GL: replace the old Device snippet with the OutputClass recipe
sudo rm -f /etc/X11/xorg.conf.d/20-modesetting.conf
bash "$(dirname "$(readlink -f "$0")")/gpu.sh"

# Disk space: apt cache and journal
sudo apt clean
sudo journalctl --vacuum-size=200M

# dunst warns about the missing AdwaitaLegacy icon theme
sudo apt install -y adwaita-icon-theme-legacy

df -h /
echo "restart X (log out and in) to apply the GPU change"
