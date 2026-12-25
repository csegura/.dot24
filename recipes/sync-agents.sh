#!/usr/bin/env bash
# sync-agents.sh — push Claude Code (~/.claude), Codex CLI (~/.codex), and
# herdr (~/.codex/herdr-agent-state.sh, ~/.config/herdr/config.toml) config
# to another server over rsync/ssh.
# Usage: sync-agents.sh user@host [-i|--key KEYFILE] [-n|--dry-run] [-v|--verbose]
#
# Only portable config is synced — not session/project history, caches,
# logs, installed plugin payloads, or account credentials (.credentials.json,
# auth.json): the destination re-authenticates itself on first use.

set -euo pipefail

# ---------------------------------------------------------------------------
# Claude Code config (local path -> same relative path on remote). Directories
# get a trailing "/" so rsync copies their contents, not the dir itself
# nested one level deeper.
# ---------------------------------------------------------------------------
CLAUDE_CONFIG=(
  "${HOME}/.claude/CLAUDE.md"
  "${HOME}/.claude/GUIA.md"
  "${HOME}/.claude/settings.json"
  "${HOME}/.claude/agents/"
  "${HOME}/.claude/commands/"
  "${HOME}/.claude/skills/"
  "${HOME}/.claude/hooks/"
  "${HOME}/.claude/docs/"
  "${HOME}/.claude/scripts/"
  "${HOME}/.claude/themes/"
  "${HOME}/.claude/voices/"   # used by speak.*/elevenlabs_speak.py below
  "${HOME}/.claude/chatterbox.py"
  "${HOME}/.claude/elevenlabs_speak.py"
  "${HOME}/.claude/show-toast.ps1"
  "${HOME}/.claude/speak.ps1"
  "${HOME}/.claude/speak.sh"
  "${HOME}/.claude/statusline.sh"
)

# ---------------------------------------------------------------------------
# Codex CLI config
# ---------------------------------------------------------------------------
CODEX_CONFIG=(
  "${HOME}/.codex/config.toml"
  "${HOME}/.codex/hooks.json"
  "${HOME}/.codex/rules/"
  "${HOME}/.codex/skills/"
  "${HOME}/.codex/memories/"
  "${HOME}/.codex/herdr-agent-state.sh"
)

# ---------------------------------------------------------------------------
# herdr config. ~/.config/herdr/ also holds logs, sockets, session state and
# a .bak file — only config.toml is portable config, so it's listed
# explicitly rather than syncing the directory wholesale. herdr-gui's
# connections.json is deliberately excluded (600-permissioned, likely holds
# connection details).
# ---------------------------------------------------------------------------
HERDR_CONFIG=(
  "${HOME}/.config/herdr/config.toml"
)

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

ssh "${SSH_OPTS[@]}" "$REMOTE" 'mkdir -p ~/.claude ~/.codex ~/.config/herdr'

SYNCED=0
SKIPPED=0
FAILED=()

sync_item() {
  local src="$1"
  # Strip $HOME prefix to get the destination path relative to remote $HOME
  local rel="${src#"${HOME}"/}"
  local check_path="${src%/}"
  if [[ ! -e "$check_path" ]]; then
    log WARN "Not found, skipping: $src"
    SKIPPED=$((SKIPPED + 1))
    return
  fi
  local dest_dir
  dest_dir=$(dirname "${rel%/}")
  ssh "${SSH_OPTS[@]}" "$REMOTE" "mkdir -p '${dest_dir}'"
  if rsync "${RSYNC_OPTS[@]}" "$src" "${REMOTE}:${rel}"; then
    log OK "${rel} synced"
    SYNCED=$((SYNCED + 1))
  else
    log ERROR "${rel} rsync failed"
    FAILED+=("$rel")
  fi
}

echo ""
log INFO "${BOLD}=== Claude Code (~/.claude) ===${RESET}"
for src in "${CLAUDE_CONFIG[@]}"; do
  sync_item "$src"
done

echo ""
log INFO "${BOLD}=== Codex CLI (~/.codex) ===${RESET}"
for src in "${CODEX_CONFIG[@]}"; do
  sync_item "$src"
done

echo ""
log INFO "${BOLD}=== herdr (~/.config/herdr) ===${RESET}"
for src in "${HERDR_CONFIG[@]}"; do
  sync_item "$src"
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
