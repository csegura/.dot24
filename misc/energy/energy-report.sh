#!/usr/bin/env bash
# energy-report.sh — system energy & thermal status report
# Usage: energy-report.sh [-v|--verbose]
#
# Shows: CPU governor/freq/turbo, temperatures, load, memory,
#        disk APM state, PCIe ASPM policy, top CPU consumers,
#        TLP status summary.

set -euo pipefail

VERBOSE=false
for arg in "$@"; do
  case "$arg" in
    -v|--verbose) VERBOSE=true ;;
    -h|--help)
      sed -n '2,9p' "$0" | sed 's/^# \?//'; exit 0 ;;
  esac
done

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
bold()  { printf '\033[1m%s\033[0m\n' "$*"; }
sep()   { printf '\033[2m%s\033[0m\n' "$(printf '─%.0s' {1..60})"; }
label() { printf '  \033[1;36m%-24s\033[0m %s\n' "$1" "$2"; }
ok()    { printf '  \033[1;32m%-24s\033[0m %s\n' "$1" "$2"; }
warn()  { printf '  \033[1;33m%-24s\033[0m %s\n' "$1" "$2"; }
bad()   { printf '  \033[1;31m%-24s\033[0m %s\n' "$1" "$2"; }

# Read a sysfs value safely
sysrd() { cat "$1" 2>/dev/null || echo ""; }

# ---------------------------------------------------------------------------
# CPU
# ---------------------------------------------------------------------------
bold "═══ CPU"
sep

GOVERNOR=$(sysrd /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor)
MAX_KHZ=$(sysrd /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq)
CUR_KHZ=$(sysrd /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq)
NO_TURBO=$(sysrd /sys/devices/system/cpu/intel_pstate/no_turbo)
THREADS=$(nproc)

cur_mhz=$(( ${CUR_KHZ:-0} / 1000 ))
max_mhz=$(( ${MAX_KHZ:-0} / 1000 ))

[[ "$GOVERNOR" == "powersave" ]] \
  && ok  "Governor:" "$GOVERNOR" \
  || warn "Governor:" "$GOVERNOR  ⚠ (expected: powersave)"

label "Freq (cur / max):" "${cur_mhz} MHz / ${max_mhz} MHz"
label "Threads:" "$THREADS"

if [[ "$NO_TURBO" == "1" ]]; then
  ok  "Turbo boost:" "disabled ✔"
elif [[ -n "$NO_TURBO" ]]; then
  warn "Turbo boost:" "enabled  ⚠"
fi

# CPU load from /proc/stat
read -r _ u n s i ow _ < /proc/stat
total=$(( u + n + s + i + ow ))
used=$(( u + n + s ))
load_pct=$(awk "BEGIN{printf \"%.1f\", 100*${used}/${total}}")
label "Instantaneous load:" "${load_pct}%"

# System load averages
load_avg=$(awk '{print $1" "$2" "$3}' /proc/loadavg)
uptime_s=$(awk '{printf "%dd %02dh %02dm", $1/86400, ($1%86400)/3600, ($1%3600)/60}' /proc/uptime)
label "Load avg (1/5/15m):" "$load_avg"
label "Uptime:" "$uptime_s"
echo

# ---------------------------------------------------------------------------
# Temperatures
# ---------------------------------------------------------------------------
bold "═══ Temperatures"
sep

# thermal zones
for zone in /sys/class/thermal/thermal_zone*/; do
  type=$(sysrd "${zone}type")
  temp_raw=$(sysrd "${zone}temp")
  [[ -z "$temp_raw" ]] && continue
  temp=$(( temp_raw / 1000 ))
  if   (( temp >= 85 )); then bad  "${type}:" "${temp}°C  ⚠ HIGH"
  elif (( temp >= 70 )); then warn "${type}:" "${temp}°C"
  else                        ok   "${type}:" "${temp}°C"
  fi
done

# coretemp hwmon
for h in /sys/class/hwmon/hwmon*/; do
  hname=$(sysrd "${h}name")
  [[ "$hname" != "coretemp" ]] && continue
  for f in "${h}"temp*_input; do
    [[ -f "$f" ]] || continue
    label_file="${f/_input/_label}"
    lbl=$(sysrd "$label_file")
    val=$(sysrd "$f")
    [[ -z "$val" ]] && continue
    deg=$(( val / 1000 ))
    if   (( deg >= 85 )); then bad  "${lbl}:" "${deg}°C  ⚠ HIGH"
    elif (( deg >= 70 )); then warn "${lbl}:" "${deg}°C"
    else                        ok   "${lbl}:" "${deg}°C"
    fi
  done
done
echo

# ---------------------------------------------------------------------------
# Memory
# ---------------------------------------------------------------------------
bold "═══ Memory"
sep
free -h | awk '
  NR==2 {
    printf "  %-24s %s / %s  (free: %s  cache: %s)\n",
      "RAM:", $3, $2, $4, $6
  }
  NR==3 {
    printf "  %-24s %s / %s\n", "Swap:", $3, $2
  }
'
echo

# ---------------------------------------------------------------------------
# Disk power state
# ---------------------------------------------------------------------------
bold "═══ Disks"
sep
for dev in /dev/sd? /dev/nvme?n?; do
  [[ -b "$dev" ]] || continue
  devname=$(basename "$dev")

  apm=""
  state=""
  if command -v hdparm &>/dev/null; then
    apm=$(sudo hdparm -B "$dev" 2>/dev/null | awk -F= '/APM_level/{gsub(/ /,"",$2); print $2}')
    state=$(sudo hdparm -C "$dev" 2>/dev/null | awk -F: '/drive state/{gsub(/ /,"",$2); print $2}')
  fi

  model=$(cat /sys/block/${devname}/device/model 2>/dev/null | tr -s ' ' | sed 's/[[:space:]]*$//')
  size=$(lsblk -dn -o SIZE "$dev" 2>/dev/null || echo "?")

  info="${model:-?}  ${size}"
  [[ -n "$state" ]] && info+="  state: ${state}"
  [[ -n "$apm"   ]] && info+="  APM: ${apm}"

  if [[ "$state" == *"standby"* || "$state" == *"sleeping"* ]]; then
    ok  "${devname}:" "$info"
  else
    label "${devname}:" "$info"
  fi
done
echo

# ---------------------------------------------------------------------------
# PCIe ASPM
# ---------------------------------------------------------------------------
bold "═══ PCIe / Power policies"
sep
aspm=$(sysrd /sys/module/pcie_aspm/parameters/policy | grep -oP '\[.*?\]' | tr -d '[]')
if [[ "$aspm" == "powersupersave" ]]; then
  ok  "PCIe ASPM:" "$aspm ✔"
elif [[ "$aspm" == "powersave" ]]; then
  ok  "PCIe ASPM:" "$aspm"
else
  warn "PCIe ASPM:" "${aspm:-unknown}  ⚠ (expected: powersupersave)"
fi

# CPU energy performance preference
epp=$(sysrd /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference)
[[ -n "$epp" ]] && label "Energy perf pref:" "$epp"

echo

# ---------------------------------------------------------------------------
# Top CPU consumers
# ---------------------------------------------------------------------------
bold "═══ Top Processes (CPU)"
sep
ps -eo pid,comm,pcpu,pmem --sort=-pcpu --no-headers | head -8 | \
  awk '{printf "  %-8s %-22s %5s%%  mem:%s%%\n", $1, $2, $3, $4}'
echo

# ---------------------------------------------------------------------------
# TLP summary
# ---------------------------------------------------------------------------
if command -v tlp-stat &>/dev/null; then
  bold "═══ TLP"
  sep
  tlp-stat -s 2>/dev/null | grep -E "State|Mode|Power source|Last run" | sed 's/^/  /'
  echo

  if $VERBOSE; then
    bold "═══ TLP (full)"
    sep
    tlp-stat 2>/dev/null | sed 's/^/  /'
    echo
  fi
fi