#!/usr/bin/env bash
# sync-extensions.sh — push the personal Chrome extension folders to another
# machine over rsync/ssh, to load there with chrome://extensions -> Load unpacked.
# Usage: sync-extensions.sh user@host [-i|--key KEYFILE] [--no-env] [-n|--dry-run] [-v|--verbose]
#
# Folders land in ~/ext/<name>/ on the destination. .git, dist/ and node_modules
# are never copied. .env files (API keys) are copied unless --no-env is given.

set -euo pipefail

SRC_DIR="${EXT_SRC_DIR:-/mnt/e/prj/RH}"
DEST_DIR="ext"
EXTENSIONS=(
  fold_extension
  qblock_extension
  qgpt_extension
  tts_extension
)

usage() { echo "Usage: $0 user@host [-i|--key KEYFILE] [--no-env] [-n|--dry-run] [-v|--verbose]"; }

if [[ $# -eq 0 ]]; then
  usage
  exit 2
fi

REMOTE="$1"
shift

SSH_KEY=""
WITH_ENV=true
DRY_RUN=false
VERBOSE=false
while [[ $# -gt 0 ]]; do
  case "$1" in
    -i|--key) SSH_KEY="$2"; shift 2 ;;
    --no-env) WITH_ENV=false; shift ;;
    -n|--dry-run) DRY_RUN=true; shift ;;
    -v|--verbose) VERBOSE=true; shift ;;
    *) echo "Unknown argument: $1"; usage; exit 2 ;;
  esac
done

SSH_OPTS=()
[[ -n "$SSH_KEY" ]] && SSH_OPTS+=(-i "$SSH_KEY")

if [[ -t 1 ]]; then
  RED='\033[0;31m' GREEN='\033[0;32m' YELLOW='\033[1;33m'
  BLUE='\033[0;34m' BOLD='\033[1m' RESET='\033[0m'
else
  RED='' GREEN='' YELLOW='' BLUE='' BOLD='' RESET=''
fi

log() {
  local level="$1"; shift
  local color=""
  case "$level" in
    INFO)  color="$BLUE"   ;;
    OK)    color="$GREEN"  ;;
    WARN)  color="$YELLOW" ;;
    ERROR) color="$RED"    ;;
  esac
  echo -e "${color}[$(date +%H:%M:%S)] [$level] $*${RESET}"
}

RSYNC_OPTS=(-a --delete --info=progress2
  --exclude=.git --exclude=dist/ --exclude=node_modules/ --exclude=__pycache__/)
$WITH_ENV || RSYNC_OPTS+=(--exclude=.env)
$DRY_RUN && RSYNC_OPTS+=(--dry-run)
$VERBOSE && RSYNC_OPTS+=(-v)
[[ -n "$SSH_KEY" ]] && RSYNC_OPTS+=(-e "ssh -i $SSH_KEY")

$DRY_RUN && log WARN "DRY-RUN mode — no data will be transferred"
log INFO "${BOLD}Sync started${RESET} → ${REMOTE}:~/${DEST_DIR}"

if ! ssh "${SSH_OPTS[@]}" -o ConnectTimeout=10 "$REMOTE" "exit 0"; then
  log ERROR "Cannot reach ${REMOTE}. Aborting."
  exit 1
fi
ssh "${SSH_OPTS[@]}" "$REMOTE" "mkdir -p ~/${DEST_DIR}"

SYNCED=0
SKIPPED=0
FAILED=()
for name in "${EXTENSIONS[@]}"; do
  src="${SRC_DIR}/${name}"
  if [[ ! -d "$src" ]]; then
    log WARN "Not found, skipping: $src"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi
  if rsync "${RSYNC_OPTS[@]}" "${src}/" "${REMOTE}:${DEST_DIR}/${name}/"; then
    log OK "$name synced"
    SYNCED=$((SYNCED + 1))
  else
    log ERROR "$name rsync failed"
    FAILED+=("$name")
  fi
done

echo ""
if [[ ${#FAILED[@]} -gt 0 ]]; then
  log ERROR "Completed with errors — synced: ${SYNCED}, skipped: ${SKIPPED}, failed: ${FAILED[*]}"
  exit 1
fi
log OK "${BOLD}Sync complete${RESET} — synced: ${SYNCED}, skipped: ${SKIPPED}"
log INFO "On the destination: chrome://extensions -> Developer mode -> Load unpacked -> ~/${DEST_DIR}/<name>"
log INFO "After a re-sync, press the reload icon on each extension."
