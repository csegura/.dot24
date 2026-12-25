#!/usr/bin/env bash
set -euo pipefail

menu() { rofi -dmenu -i -p "$1"; }
confirm() { [[ "$(printf 'no\nyes' | menu "$1?")" == yes ]]; }

choice="$(printf 'lock\nsuspend\nlogout\nreboot\npoweroff' | menu system)" || exit 0

case "$choice" in
  lock) i3lock -c 000000 ;;
  suspend) systemctl suspend ;;
  logout) confirm logout && i3-msg exit ;;
  reboot) confirm reboot && systemctl reboot ;;
  poweroff) confirm poweroff && systemctl poweroff -i ;;
esac
exit 0
