#!/usr/bin/env bash
#DOC: Install fonts
set -euo pipefail

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# JetBrains Mono
wget -P "$tmp" https://download.jetbrains.com/fonts/JetBrainsMono-1.0.0.zip
unzip -d "$tmp" "$tmp/JetBrainsMono-1.0.0.zip"
sudo mv "$tmp"/JetBrainsMono-*.ttf /usr/share/fonts/

# Font Awesome (i3status icons) and color emoji
sudo apt install fonts-font-awesome fonts-noto-color-emoji
fc-cache -f
