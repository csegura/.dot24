#!/usr/bin/env bash
# sync-local-tools.sh — push personal ~/.local/bin CLI tools + their configs
# to another server over rsync/ssh.
# Usage: sync-local-tools.sh user@host [-n|--dry-run] [-v|--verbose]

set -euo pipefail

# ---------------------------------------------------------------------------
# Binaries (~/.local/bin/<name> -> remote ~/.local/bin/<name>)
# ---------------------------------------------------------------------------
BINARIES=(
  qnot
  qnotes   # dependency: qnot shells out to this
  qgpt
  qgit
  agent-log
  minicalc
  miniword
  remd
)

# ---------------------------------------------------------------------------
# Configs (local path -> same relative path on remote). Directories get a
# trailing "/" so rsync copies their contents, not the dir itself nested
# one level deeper.
# ---------------------------------------------------------------------------
CONFIGS=(
  "${HOME}/.env.qnotes"
  "${HOME}/.config/qgpt/"
  "${HOME}/.config/qgit/"
  "${HOME}/.config/.env.minicalc"
  "${HOME}/.config/.env.miniword"
  "${HOME}/.config/remd/"
)

# ---------------------------------------------------------------------------
# Args
# ---------------------------------------------------------------------------
if [[ $# -eq 0 ]]; then
  echo "Usage: $0 user@host [-n|--dry-run] [-v|--verbose]"
  exit 2
fi

REMOTE="$1"
shift

DRY_RUN=false
VERBOSE=false
for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) DRY_RUN=true  ;;
    -v|--verbose) VERBOSE=true  ;;
    *) echo "Unknown argument: $arg"; echo "Usage: $0 user@host [-n|--dry-run] [-v|--verbose]"; exit 2 ;;
  esac
done

# ---------------------------------------------------------------------------
# Colors & logging
# ---------------------------------------------------------------------------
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

RSYNC_OPTS=(-a --info=progress2)
$DRY_RUN && RSYNC_OPTS+=(--dry-run)
$VERBOSE && RSYNC_OPTS+=(-v)

# ---------------------------------------------------------------------------
# Start
# ---------------------------------------------------------------------------
$DRY_RUN && log WARN "DRY-RUN mode — no data will be transferred"
log INFO "${BOLD}Sync started${RESET} → ${REMOTE}"

log INFO "Checking SSH connectivity to ${REMOTE}..."
if ! ssh -o ConnectTimeout=10 -o BatchMode=yes "$REMOTE" "exit 0" 2>/dev/null; then
  log ERROR "Cannot reach ${REMOTE}. Aborting."
  exit 1
fi
log OK "SSH connection OK"

ssh "$REMOTE" 'mkdir -p ~/.local/bin ~/.config'

SYNCED=0
SKIPPED=0
FAILED=()

echo ""
log INFO "${BOLD}=== Binaries ===${RESET}"
for name in "${BINARIES[@]}"; do
  src="${HOME}/.local/bin/${name}"
  if [[ ! -e "$src" ]]; then
    log WARN "Not found, skipping: $src"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi
  if rsync "${RSYNC_OPTS[@]}" "$src" "${REMOTE}:.local/bin/"; then
    log OK "$name synced"
    SYNCED=$((SYNCED + 1))
  else
    log ERROR "$name rsync failed"
    FAILED+=("$name")
  fi
done

echo ""
log INFO "${BOLD}=== Configs ===${RESET}"
for src in "${CONFIGS[@]}"; do
  # Strip $HOME prefix to get the destination path relative to remote $HOME
  rel="${src#"${HOME}"/}"
  check_path="${src%/}"
  if [[ ! -e "$check_path" ]]; then
    log WARN "Not found, skipping: $src"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi
  dest_dir=$(dirname "${rel%/}")
  ssh "$REMOTE" "mkdir -p '${dest_dir}'"
  if rsync "${RSYNC_OPTS[@]}" "$src" "${REMOTE}:${rel}"; then
    log OK "${rel} synced"
    SYNCED=$((SYNCED + 1))
  else
    log ERROR "${rel} rsync failed"
    FAILED+=("$rel")
  fi
done

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
if [[ ${#FAILED[@]} -gt 0 ]]; then
  log ERROR "Completed with errors — synced: ${SYNCED}, skipped: ${SKIPPED}, failed: ${FAILED[*]}"
  exit 1
else
  log OK "${BOLD}Sync complete${RESET} — synced: ${SYNCED}, skipped: ${SKIPPED}"
fi
