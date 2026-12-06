#!/usr/bin/env bash
#DOC: Use the modesetting Xorg driver on Intel graphics (hardware GL)
set -euo pipefail

# A hand-made 10-backlight.conf forces Driver "intel"; move it aside first,
# or X fails with "no screens found" once the intel driver is removed.
backlight="/usr/share/X11/xorg.conf.d/10-backlight.conf"
[[ -e "$backlight" ]] && sudo mv "$backlight" "$backlight.disabled"

# The legacy intel driver asks Mesa for i965, which Mesa 25 no longer ships.
sudo rm -f /etc/X11/xorg.conf.d/20-modesetting.conf
sudo apt remove -y xserver-xorg-video-intel

echo "restart X (log out and in) to apply it"
