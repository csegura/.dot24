#!/usr/bin/env bash
set -euo pipefail

conf="/etc/X11/xorg.conf.d/30-touchpad.conf"

sudo apt install -y xinput

sudo mkdir -p "$(dirname "$conf")"
sudo tee "$conf" > /dev/null <<'EOF'
Section "InputClass"
    Identifier "touchpad"
    MatchIsTouchpad "on"
    Driver "libinput"
    Option "Tapping" "on"
    Option "ClickMethod" "clickfinger"
EndSection
EOF

echo "written: $conf"
echo "restart X to apply it"
