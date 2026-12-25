#!/usr/bin/env bash
#DOC: Install i3 window manager and link its config
set -euo pipefail

#  i3-wm, i3status, i3lock - window manager, status bar, screen locker
#  xss-lock, x11-xserver-utils - lock on suspend and idle (xset)
#  brightnessctl - brightness keys
#  rofi - application launcher ($mod+d)
#  dmenu - kept as a fallback launcher
#  autorandr - automatic monitor configuration
#  kitty - terminal ($mod+Return)
#  fonts-noto-color-emoji - emoji in kitty and the bar
#  fonts-font-awesome - bar icons
sudo apt install \
  i3-wm \
  i3status \
  i3lock \
  xss-lock \
  x11-xserver-utils \
  brightnessctl \
  dmenu \
  autorandr \
  kitty \
  rofi \
  fonts-noto-color-emoji \
  fonts-font-awesome

bash "$(dirname "$(readlink -f "$0")")/config.sh"

fc-cache -f
echo "reload i3 with \$mod+Shift+r"
