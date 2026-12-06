#!/usr/bin/env bash
set -euo pipefail

conf="/etc/X11/xorg.conf.d/20-modesetting.conf"

sudo mkdir -p "$(dirname "$conf")"
sudo tee "$conf" > /dev/null <<'CONF'
Section "OutputClass"
    Identifier "Intel Graphics"
    MatchDriver "i915"
    Driver "modesetting"
EndSection
CONF

echo "written: $conf"
echo "restart X to apply it; undo by deleting the file"
