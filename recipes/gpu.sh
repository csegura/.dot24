#!/usr/bin/env bash
set -euo pipefail

conf="/etc/X11/xorg.conf.d/20-modesetting.conf"

sudo mkdir -p "$(dirname "$conf")"
sudo tee "$conf" > /dev/null <<'CONF'
Section "Device"
    Identifier "Intel Graphics"
    Driver "modesetting"
EndSection
CONF

echo "written: $conf"
echo "restart X to apply it; undo by deleting the file"
