#!/usr/bin/env bash
set -euo pipefail

menu() { rofi -dmenu -i -p "$1"; }
notice() { rofi -e "$1"; }

wifi() {
  local state ssid password
  state="$(nmcli radio wifi)"
  ssid="$({ echo "[wifi $state: toggle]"; nmcli -t --escape no -f SSID dev wifi list | awk 'NF && !seen[$0]++'; } | menu wifi)" || return 0
  if [[ "$ssid" == "[wifi "* ]]; then
    if [[ "$state" == enabled ]]; then nmcli radio wifi off; else nmcli radio wifi on; fi
  elif ! nmcli dev wifi connect "$ssid" 2>/dev/null; then
    password="$(rofi -dmenu -password -p password </dev/null)" || return 0
    nmcli dev wifi connect "$ssid" password "$password" >/dev/null || notice "could not connect to $ssid"
  fi
}

bluetooth() {
  local power device
  [[ "$(bluetoothctl show)" == *"Powered: yes"* ]] && power=on || power=off
  device="$({ echo "[bluetooth $power: toggle]"; bluetoothctl devices | cut -d' ' -f2-; } | menu bluetooth)" || return 0
  if [[ "$device" == "[bluetooth "* ]]; then
    if [[ "$power" == on ]]; then bluetoothctl power off; else bluetoothctl power on; fi
  else
    bluetoothctl connect "${device%% *}" >/dev/null || notice "could not connect to $device"
  fi
}

display() {
  local profile
  profile="$(autorandr --list | menu display)" || return 0
  autorandr --load "$profile"
}

choice="$(printf 'wifi\nbluetooth\naudio\ndisplay' | menu settings)" || exit 0

case "$choice" in
  wifi) wifi ;;
  bluetooth) bluetooth ;;
  audio) pavucontrol ;;
  display) display ;;
esac
exit 0
