#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  up) brightnessctl set 5%+ > /dev/null ;;
  down) brightnessctl -n1 set 5%- > /dev/null ;;
esac

brightnessctl -m | cut -d, -f4 > ~/.config/brightness
pkill -USR1 -x i3status || true
