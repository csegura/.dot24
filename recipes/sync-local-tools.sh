#!/usr/bin/env bash
# sync-local-tools.sh — push personal ~/.local/bin CLI tools + their configs
# to another server over rsync/ssh.
# Usage: sync-local-tools.sh user@host [-i|--key KEYFILE] [-n|--dry-run] [-v|--verbose]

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
  agent-monitor
  agent-doc
  qtts
  qklau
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
  "${HOME}/.config/qtts/"
  "${HOME}/.local/share/qtts/models/"
  "${HOME}/.local/share/qstt/models/"
  "${HOME}/.config/qklau/config.toml"
  "${HOME}/.config/qklau/skills/"
  "${HOME}/.config/qklau.env"
  "${HOME}/.config/agent-doc/.env"
)

# qstt's binary is not copied: ~/.local/bin/qstt is a symlink into a uv
# virtualenv with absolute paths. Install it on the destination from the
# qstt project.

# ---------------------------------------------------------------------------
# Args
# ---------------------------------------------------------------------------
usage() { echo "Usage: $0 user@host [-i|--key KEYFILE] [-n|--dry-run] [-v|--verbose]"; }

if [[ $# -eq 0 ]]; then
  usage
  exit 2
fi

REMOTE="$1"
shift

SSH_KEY=""
DRY_RUN=false
VERBOSE=false
while [[ $# -gt 0 ]]; do
  case "$1" in
    -i|--key) SSH_KEY="$2"; shift 2 ;;
    -n|--dry-run) DRY_RUN=true; shift ;;
    -v|--verbose) VERBOSE=true; shift ;;
    *) echo "Unknown argument: $1"; usage; exit 2 ;;
  esac
done

SSH_OPTS=()
[[ -n "$SSH_KEY" ]] && SSH_OPTS+=(-i "$SSH_KEY")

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
[[ -n "$SSH_KEY" ]] && RSYNC_OPTS+=(-e "ssh -i $SSH_KEY")

# ---------------------------------------------------------------------------
# Start
# ---------------------------------------------------------------------------
$DRY_RUN && log WARN "DRY-RUN mode — no data will be transferred"
log INFO "${BOLD}Sync started${RESET} → ${REMOTE}"

log INFO "Checking SSH connectivity to ${REMOTE}..."
if ! ssh "${SSH_OPTS[@]}" -o ConnectTimeout=10 "$REMOTE" "exit 0"; then
  log ERROR "Cannot reach ${REMOTE}. Aborting."
  exit 1
fi
log OK "SSH connection OK"

ssh "${SSH_OPTS[@]}" "$REMOTE" 'mkdir -p ~/.local/bin ~/.config'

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
  ssh "${SSH_OPTS[@]}" "$REMOTE" "mkdir -p '${dest_dir}'"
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
