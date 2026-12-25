#!/usr/bin/env bash
set -euo pipefail

dir="$(dirname "$(readlink -f "$0")")/login-screen"
conf="/etc/lightdm/lightdm-gtk-greeter.conf"
theme="/usr/share/themes/ascii-black/gtk-3.0/gtk.css"

[[ -e "$conf.orig" ]] || sudo cp "$conf" "$conf.orig"
sudo install -D -m 644 "$dir/ascii-black/gtk-3.0/gtk.css" "$theme"
sudo install -m 644 "$dir/lightdm-gtk-greeter.conf" "$conf"

echo "written: $conf, $theme"
echo "applies at the next login screen"
