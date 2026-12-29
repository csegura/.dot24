# History

## 2026-12-29 — Install qtts_r and qstt_r from req.sh, after asking

### Summary
`req.sh` installed neither Rust tool. Both repos are private and have no releases, so they are built from source with their own `make install`, only after a y/N question per tool. They are skipped in a non-interactive run, and reported at the end if the build fails. `qtts_r`'s `make install` replaces the Python `qtts` installed with uv; `qstt_r` replaces the old `qstt` symlink.

### Steps taken
1. `req.sh` — added `install_private_rust <repo> <binary> [apt deps]`: asks first, needs `cargo` and a `gh` login, installs the apt deps with `check_package`, clones with `git` over HTTPS using `gh` as credential helper, then runs `make install`
2. `req.sh` — `gh repo clone` failed here because it uses SSH and GitHub rejects the SSH key, so the clone uses HTTPS with the `gh` credential helper
3. `req.sh` — calls for `qtts_r` (libespeak-ng1, espeak-ng-data, pulseaudio-utils, wl-clipboard) and `qstt_r` (pulseaudio-utils, wl-clipboard, ffmpeg), with `QTTS_FAILED`/`QSTT_FAILED` warnings at the end
4. Tested the no-terminal and answer-no paths, and the private clone plus `make -n install`; did not run a real install, to keep the working binaries

### Files modified
- `req.sh`
- `HISTORY.md`

## 2026-12-29 — Add sync-extensions.sh for the Chrome extensions

### Summary
The four personal Chrome extensions (fold, qblock, qgpt, tts) had no way to reach other computers. Chose the simplest option: rsync the source folders and load them unpacked, because it also works for the `.env` keys and the 43 MB tts `models/` that a Web Store package would not carry.

### Steps taken
1. `recipes/sync-extensions.sh` — same arguments as the other sync scripts (`-i`, `-n`, `-v`), plus `--no-env`; syncs each folder to `~/ext/<name>/` and excludes `.git`, `dist/`, `node_modules`
2. `readme.md` — documented usage and the Load unpacked step
3. Dry-run against `adal`: 4 extensions synced, 0 skipped

### Files modified
- `recipes/sync-extensions.sh` (new)
- `readme.md`
- `HISTORY.md`

## 2026-12-28 — Install qv from its latest release in req.sh

### Summary
`req.sh` installed only qfm from its latest GitHub release. qv had no installer, so it was missing on new machines. Generalized the qfm installer into `install_release_deb <name>` and call it for both, so each gets the latest release `.deb` with checksum verification and a warning if it fails.

### Steps taken
1. `req.sh` — renamed `install_qfm` to `install_release_deb <name>` (no behavior change for qfm); added `install_release_deb qv || QV_FAILED=1`; added a QV_FAILED warning at the end of the script
2. Verified the latest-release lookup and the qfm and qv `.deb` and checksum URLs for `amd64` (qfm v0.2.1, qv v0.1.0)

### Files modified
- `req.sh`
- `HISTORY.md`

## 2026-12-28 — Fix zfunctions.zsh parse error after reload

### Summary
`reload` (`source ~/.zshrc`) in a shell started before `645457d` failed with "defining function based on alias `o'" and "parse error near `()'". That commit removed the `o` alias from `zalias.zsh` and turned `o` into a function, but the running shell still held the old alias, and zsh refuses to define a function over an alias.

### Steps taken
1. `zsh/zfunctions.zsh` — added `unalias o 2>/dev/null` before `o()`, so re-sourcing clears a stale alias
2. Verified: sourcing with the old alias present now defines `o` as a function; a fresh load is clean

### Files modified
- `zsh/zfunctions.zsh`
- `HISTORY.md`

## 2026-12-26 — Install qfm from req.sh

### Summary
`qfm` is now required software, so `req.sh` installs or upgrades it from the latest GitHub release with `curl`. A failure is repeated at the end of the run.

### Files modified
- `req.sh`
- `misc/README.md`

## 2026-12-26 — Use qfm for `fm`

### Summary
`fm` now runs `qfm`, a Rust file manager in `/mnt/e/prj/RH/qfm`, to get sorting, a hidden-file toggle, content search and git marks. The old fzf function is kept as `fm_fzf` and is used on hosts where `qfm` is not installed.

### Files modified
- `zsh/zfunctions.zsh`
- `readme.md`

## 2026-12-26 — Add qstt models and agent-doc to sync-local-tools.sh

### Summary
Added the qstt model directory (`~/.local/share/qstt/models/`, 631 MB) and the `agent-doc` binary with its `.env` (`~/.config/agent-doc/.env`) to `recipes/sync-local-tools.sh`. The qstt binary is not copied: `~/.local/bin/qstt` is a symlink into a uv virtualenv with absolute paths, so it must be installed on the destination from the qstt project. The agent-doc `.env` holds API keys and is copied as-is, the same as the other tools' `.env` files.

### Steps taken
1. `recipes/sync-local-tools.sh` — added `agent-doc` to `BINARIES`; added `~/.config/agent-doc/.env` and `~/.local/share/qstt/models/` to `CONFIGS`; comment explaining why the qstt binary is skipped
2. `readme.md` — noted agent-doc, the agent-doc `.env`, the qstt models, and the manual qstt binary install
3. Dry-run against `adal`: 25 items synced, 0 skipped

### Files modified
- `recipes/sync-local-tools.sh`
- `readme.md`
- `HISTORY.md`

## 2026-12-25 — Add agent-monitor, qtts, qklau to sync-local-tools.sh

### Summary
Added `agent-monitor`, `qtts` and `qklau` binaries plus their config. `qtts` was first left out because `~/.local/bin/qtts` was a symlink into a uv virtualenv with absolute paths. It is now a self-contained 54 MB bundle, so it is synced like the other tools. `qtts` still needs its model files in `~/.local/share/qtts/models/`, confirmed by `qtts doctor`.

### Steps taken
1. `recipes/sync-local-tools.sh` — added `agent-monitor`, `qtts`, `qklau` to `BINARIES`; added `~/.config/qtts/`, `~/.local/share/qtts/models/`, `~/.config/qklau/config.toml`, `~/.config/qklau/skills/` and `~/.config/qklau.env` to `CONFIGS`; removed the uv-install note
2. `readme.md` — updated the sync-local-tools entry
3. Dry-run against `adal`: 22 items synced, 0 skipped

### Files modified
- `recipes/sync-local-tools.sh`
- `readme.md`

### Summary
Added `recipes/scripts/gpu-offload.sh`. Making NVIDIA the primary X11 GPU on akira (HP laptop, RTX A3000 + Intel UHD) gave black screens: all NVIDIA outputs (`DFP-0`..`DFP-4`) are disconnected because every display is wired to the Intel GPU. PRIME render offload keeps the displays on Intel and runs chosen applications on NVIDIA.

### Steps taken
1. `recipes/scripts/gpu-offload.sh` — `prime-run` plus wrappers in `/usr/local/bin` (first in `PATH`, so `dmenu_run` picks them up) for chrome, obs, vlc and code; wrappers carry a marker so `uninstall` removes only its own files
2. `readme.md` — new "GPU offload" section with the limits and the warning against primary-GPU mode

### Files modified
- `recipes/scripts/gpu-offload.sh`
- `readme.md`

## 2026-10-29 — Move stash-to-history binding from Ctrl+O to Ctrl+S

### Summary
Moved the `to-history` widget (silently stashes the current line into history and clears the prompt) from Ctrl+O to Ctrl+S, freeing Ctrl+O back to zsh's default binding. Ctrl+S defaults to XON/XOFF terminal flow control (freezes the terminal until Ctrl+Q) rather than reaching zsh at all, so `stty -ixon` was needed first to actually free the key up.

### Steps taken
1. `zsh/zbindings.zsh` — added `[[ -t 0 ]] && stty -ixon` (guarded for non-interactive/non-tty shells) right above the binding, then changed `bindkey '^o' to-history` to `bindkey '^s' to-history`
2. `readme.md` — added the Ctrl+S entry to the zsh History keybindings list (it had never been documented under its old Ctrl+O binding either)
3. Verified via a live tmux session: Ctrl+S silently stashes the current line into history and clears the prompt (confirmed via `history | tail`), and the terminal stays fully responsive afterward — no XOFF freeze

### Files modified
- `zsh/zbindings.zsh`
- `readme.md`

## 2026-10-18 — Add herdr config to sync-agents.sh

### Summary
Added herdr config to `recipes/sync-agents.sh`. Found two gaps: `~/.codex/herdr-agent-state.sh` wasn't covered by `CODEX_CONFIG` (its `.claude/hooks/` counterpart already was, since `hooks/` syncs wholesale), and herdr's own config lives entirely outside `~/.claude`/`~/.codex` at `~/.config/herdr/config.toml` — the rest of that directory (logs, sockets, `.bak`, session state) is runtime noise, same "config only" rule already applied to `.claude`/`.codex`. `~/.config/herdr-gui/connections.json` (600-permissioned, likely connection details) excluded on the same precedent as account credentials.

### Steps taken
1. `recipes/sync-agents.sh` — added `herdr-agent-state.sh` to `CODEX_CONFIG`; added a new `HERDR_CONFIG` array (`~/.config/herdr/config.toml` only) with its own sync section and `mkdir -p ~/.config/herdr` in the pre-create step; updated the header comment
2. `readme.md` — updated the description to mention herdr and the newly-excluded `herdr-gui/connections.json`
3. Verified against `adal`: dry-run listed exactly 24 items (17 Claude + 6 Codex + 1 herdr); real run synced correctly; confirmed only `config.toml` landed in `~/.config/herdr/` on the target, with its own pre-existing logs/sockets/session state untouched

### Files modified
- `recipes/sync-agents.sh`
- `readme.md`

## 2026-10-17 — Add -i/--key flag to sync-agents.sh and sync-local-tools.sh

### Summary
Added an explicit SSH identity option to both sync scripts so a specific key can be targeted per-run instead of relying on `~/.ssh/config`/agent defaults — needed for hosts without a configured `Host` entry or with multiple keys.

### Steps taken
1. `recipes/sync-agents.sh` — added `-i|--key KEYFILE` to the arg parser (switched from a `for` loop to a `while`/`shift` loop to support a flag with a value), built an `SSH_OPTS` array and threaded it through the connectivity check and both `ssh ... mkdir -p` calls, and added `-e "ssh -i $SSH_KEY"` to `RSYNC_OPTS` when a key is given
2. `recipes/sync-local-tools.sh` — same change, applied identically (its Binaries loop's `ssh`/`rsync` calls and the Configs loop's own `ssh ... mkdir -p` call both updated)
3. `readme.md` — updated both usage lines
4. Verified on both scripts: usage/unknown-flag error paths still exit 2; `-i ~/.ssh/nikita` dry-run against `adal` succeeds; a nonexistent key path produces ssh's own "Identity file ... not accessible" warning (proving the flag is actually wired through, not silently ignored)

### Files modified
- `recipes/sync-agents.sh`
- `recipes/sync-local-tools.sh`
- `readme.md`

## 2026-10-14 — Fix sync scripts' SSH check rejecting password-only hosts

### Summary
`sync-agents.sh`/`sync-local-tools.sh` against a password-only host (no SSH key configured) failed immediately at the connectivity check with "Cannot reach ... Aborting", even though the host was reachable and the password was valid. Root cause: the check ran `ssh -o BatchMode=yes ...`, which disables all interactive prompts including password — it's meant to fail fast when no auth method works at all, but it also blocks legitimate password auth before it gets a chance to prompt. The actual rsync transfers later in each script never set `BatchMode`, so only this early gate was overly strict.

### Steps taken
1. `recipes/sync-agents.sh`, `recipes/sync-local-tools.sh` — dropped `-o BatchMode=yes` (and the `2>/dev/null` that was hiding the real ssh error) from the connectivity check in both, keeping `-o ConnectTimeout=10` so a genuinely unreachable host still fails fast
2. Verified: an unreachable IP still fails in ~3s ("No route to host"); a password-only host now actually attempts auth instead of refusing instantly (confirmed via the askpass fallback path in a non-tty shell — a real terminal will show the normal password prompt)

### Files modified
- `recipes/sync-agents.sh`
- `recipes/sync-local-tools.sh`

## 2026-10-13 — Add sync-agents.sh for Claude Code + Codex CLI config

### Summary
Added a script to push Claude Code (`~/.claude`) and Codex CLI (`~/.codex`) config to another server, modeled on `recipes/sync-local-tools.sh`. Both directories are dominated by session/cache state (`~/.claude` 1.2G, `~/.codex` 4.1G total) rather than config, so the script uses an explicit allowlist — same style as `sync-local-tools.sh` — instead of syncing the directories wholesale: only `settings.json`/`CLAUDE.md`/`agents/`/`commands/`/`skills/`/`hooks/`/etc. and `config.toml`/`hooks.json`/`rules/`/`skills/`/`memories/`. Session/project history, caches, logs, installed plugin payloads, and account-level OAuth credentials (`.credentials.json`, `auth.json`) are deliberately excluded — the destination re-authenticates itself rather than inheriting this machine's login.

### Steps taken
1. `recipes/sync-agents.sh` — new script: `CLAUDE_CONFIG`/`CODEX_CONFIG` arrays, a shared `sync_item()` helper (both sections had identical per-item logic to `sync-local-tools.sh`'s config loop, so factored it out instead of duplicating), same flag parsing/logging/SSH-check/summary conventions as the existing script
2. `readme.md` — documented the script under the existing "Sync local tools to another server" section
3. Verified end-to-end against the real `adal` server: dry-run listed exactly the 22 allowlisted items with nothing from session/cache/credentials, real run synced all 22, confirmed `.credentials.json`/`auth.json` on the destination were untouched (not overwritten by the sync), and a second run was a clean no-op

### Files modified
- `recipes/sync-agents.sh` (new)
- `readme.md`

## 2026-09-30 — Add rich `make <TAB>` completion (target list with descriptions)

### Summary
Added a `make <TAB>` completion that lists targets alongside their `## description` comments (same convention already read by `mk()`), matching the richer completion experience `kill <TAB>` already has. First attempt shadowed the system `_make` via `fpath`, but that silently failed: Ubuntu's zsh ships a precompiled digest (`/usr/share/zsh/functions/Completion/Unix.zwc`) covering the whole system completion tree, and digests take priority over a same-named plain-text function placed earlier in `fpath` — confirmed by testing against a real Makefile in `/mnt/e/prj/RH/qblock_extension`, where completion kept showing the system's target+variable+file dump regardless of fpath order or a rebuilt `.zcompdump`. Fixed by binding a distinctly-named function via `compdef` instead, which sidesteps fpath/digest resolution entirely.

### Steps taken
1. `zsh/zcompletion.zsh` — defined `_make_target_completion()` inline (locates `Makefile`/`makefile`/`GNUmakefile`, parses `target: ## description` lines, falls back to bare name when no `##` comment is present, feeds the result to `_describe`) and bound it with `compdef _make_target_completion make` after `compinit`
2. Removed the earlier `zsh/completions/_make` file and the `fpath=(...)` line — the fpath-shadowing approach, since it doesn't work on this system due to the `Unix.zwc` digest
3. Verified end-to-end via tmux-driven real Tab presses: target+description listing, fallback for undocumented targets, correct plain-name insertion on selection, and actual `make <target>` execution

### Files modified
- `zsh/zcompletion.zsh`

## Add sync script for personal ~/.local/bin CLI tools

### Summary
Added a script to push personal CLI tools (`qnot`, `qgpt`, `qgit`, `agent-log`, `minicalc`, `miniword`, `remd`) and their configs from `~/.local/bin`/`~/.config` to another server over rsync/ssh — these tools live outside the dotfiles symlink system entirely, so there was previously no way to deploy them to a new machine. Investigation surfaced that `qnot` depends on a separate `qnotes` binary and `~/.env.qnotes` (a top-level dotfile, not under `~/.config`) — both included so `qnot` actually works on the destination.

### Steps taken
1. `recipes/sync-local-tools.sh` — new script: takes `user@host` as a required argument, syncs 8 binaries to remote `~/.local/bin/` and 6 config paths to their matching relative location, skipping (warning, not failing) any missing local file; supports `-n|--dry-run`/`-v|--verbose`
2. `readme.md` — documented the script under a new "Sync local tools to another server" section
3. First real run against `adal` failed on the host-key auth step: `adal` had no `~/.ssh/config` entry, so SSH fell back to default identities (none authorized there) — added a `Host adal` entry alongside the other personal-server entries (`akira`, `z0ne.ddns.net`), using `~/.ssh/nikita` like they do
4. First real run also hit `((SYNCED++))`/`((SKIPPED++))` aborting the script under `set -e` — `((expr++))` returns the *pre-increment* value as its exit status, so the very first increment from 0 evaluates falsy and kills the script. Replaced with `SYNCED=$((SYNCED + 1))`/`SKIPPED=$((SKIPPED + 1))` (plain assignment, always exit 0)
5. Verified end-to-end against the real `adal` server: all 8 binaries + 6 configs transferred, correct permissions/paths on the remote, and `qnot --help` runs successfully there using the synced config

### Files modified
- `recipes/sync-local-tools.sh` (new)
- `readme.md`
- `~/.ssh/config` (outside the dotfiles repo — added `Host adal` entry)

## 2026-03-22 — Fix bat and zoxide installation on ARM/aarch64

### Summary
Fixed `req.sh` to correctly install `bat` and `zoxide` on aarch64 systems. Separated aarch64 from 32-bit ARM, removed wrong ARM fallback for batcat, fixed reversed symlink direction, and added curl fallback for zoxide on older distros.

### Steps taken
1. `req.sh:26` — Changed `aarch64) ARCH="arm"` to `aarch64) ARCH="arm64"` to distinguish 64-bit ARM from 32-bit
2. `req.sh:57` — Removed `bat` as ARM alternative from `check_package batcat bat` since `batcat` is correct on all Debian/Ubuntu architectures
3. `req.sh:59-69` — Replaced `check_package zoxide` with fallback logic: tries apt first, falls back to official curl installer if not in repos
4. `req.sh:82-84` — Fixed symlink direction: now creates `bat -> batcat` (was backwards, creating `batcat -> bat`)

### Files modified
- `req.sh`

## 2026-03-17 — Fix sudo password visible in fkill()

### Summary
Added `sudo -v` before fzf to cache credentials upfront, preventing password from being visible inside fzf's `execute-silent`.

### Steps taken
1. `zsh/zfunctions.zsh:106` — Added `sudo -v || return 1` before the fzf call

### Files modified
- `zsh/zfunctions.zsh`

## 2026-03-17 — Enhance fkill() with in-place kill via ctrl-k

### Summary
Reworked `fkill()` so processes can be killed without leaving fzf. `ctrl-k` kills the selected process and reloads the list; `enter` kills and exits. This allows killing multiple processes in a single fzf session.

### Steps taken
1. `zsh/zfunctions.zsh:105-115` — Replaced single-select fkill with fzf `--bind` using `execute-silent` + `reload` for ctrl-k, and `execute-silent` + `abort` for enter

### Files modified
- `zsh/zfunctions.zsh`

## 2026-03-15 — Fix fm() variable value leak when navigating directories

### Summary
Moved `local selection key file` declarations from inside the `while true` loop to before it. In zsh, re-declaring `local` on an already-local variable that has a value prints `varname=value`, causing debug-like output on subsequent loop iterations (e.g., when navigating into a directory).

### Steps taken
1. `zsh/zfunctions.zsh:204-206` — Moved `local selection`, `local key file` from inside the loop to a single `local selection key file` before `while true`

### Files modified
- `zsh/zfunctions.zsh`

## 2026-03-15 — Fix fm() ctrl-e debug output leak

### Summary
Moved `ctrl-e:execute(echo {+} | xargs -o vim)` binding from `FZF_DEFAULT_OPTS` to `FZF_CTRL_T_OPTS`. The global binding was overriding `fm()`'s `--expect='ctrl-e,ctrl-x'` (same root cause as the ctrl-v fix). Now ctrl-e works correctly in `fm()` while still opening vim from Ctrl+T.

### Steps taken
1. `zsh/zexports.zsh:63` — Removed `--bind 'ctrl-e:execute(echo {+} | xargs -o vim)'` from `FZF_DEFAULT_OPTS`
2. `zsh/zexports.zsh:66` — Appended `--bind 'ctrl-e:execute(echo {+} | xargs -o vim)'` to `FZF_CTRL_T_OPTS`

### Files modified
- `zsh/zexports.zsh`

## 2026-03-15 — Remap fzf.vim vsplit from Ctrl+V to Alt+V

### Summary
Added `g:fzf_action` to vimrc remapping vsplit from `ctrl-v` to `alt-v`. Windows Terminal on WSL2 intercepts Ctrl+V as paste at the terminal emulator level, so the keypress never reaches fzf inside vim.

### Steps taken
1. `vim/vimrc:26` — Added `let g:fzf_action = { 'ctrl-t': 'tab split', 'ctrl-x': 'split', 'alt-v': 'vsplit' }`

### Files modified
- `vim/vimrc`

## 2026-03-15 — Fix Ctrl+V not opening buffer in vsplit from fzf.vim

### Summary
Moved `ctrl-v:execute(code {+})` binding from `FZF_DEFAULT_OPTS` to `FZF_CTRL_T_OPTS`. The global binding was overriding fzf.vim's `--expect=ctrl-v` for vsplit, causing it to open VS Code instead.

### Steps taken
1. `zsh/zexports.zsh:64` — Removed `--bind 'ctrl-v:execute(code {+})'` from `FZF_DEFAULT_OPTS`
2. `zsh/zexports.zsh:67` — Appended `--bind 'ctrl-v:execute(code {+})'` to `FZF_CTRL_T_OPTS`

### Files modified
- `zsh/zexports.zsh`

## 2026-03-14 — Fix fm debug output when invoked via Ctrl+E

### Summary
Replaced `head -1` / `tail -1` with zsh parameter expansion (`${selection%%$'\n'*}` / `${selection##*$'\n'}`) to parse fzf `--expect` output. The subprocess + here-string approach leaked variable values (`key=''`, `file=..`) to the terminal.

### Steps taken
1. `zsh/zfunctions.zsh:217-218` — Replaced `head`/`tail` with pure zsh string operations

### Files modified
- `zsh/zfunctions.zsh`

## 2026-03-11 — Fix slow prompt in git repositories

### Summary
Optimized `+vi-git_status()` hook in `zvcs.zsh` to reduce subprocess spawns from ~9 to ~3. Replaced 4 `grep|wc` pipelines with a single `awk` pass, combined 3 remote/rev-list calls into 1 `git rev-list --left-right --count`, and disabled redundant `check-for-changes`/`get-revision` vcs_info settings.

### Steps taken
1. `zsh/zvcs.zsh:14-15` — Set `get-revision false` and `check-for-changes false`
2. `zsh/zvcs.zsh:23-55` — Replaced hook body: single `awk` for status parsing, `git rev-list --left-right --count` for ahead/behind, arithmetic conditionals for indicators

### Files modified
- `zsh/zvcs.zsh`

## 2026-03-11 — Fix background jobs (`&`) running in foreground

### Summary
Added `setopt MONITOR` to `.zshrc` to explicitly enable job control. Without it, something in the init chain was disabling the `MONITOR` option, causing `&` to not background jobs and Ctrl+Z to not suspend them.

### Steps taken
1. `zsh/.zshrc:30` — Added `setopt MONITOR` after `unsetopt CORRECT`

### Files modified
- `zsh/.zshrc`

## 2026-03-11 — Fix Ctrl+E not launching fm-widget

### Summary
Moved `bindkey '^E' fm-widget` from `zfunctions.zsh` to `zbindings.zsh` so it runs after `bindkey -v` (which resets the vi keymap and wiped the binding).

### Steps taken
1. `zsh/zfunctions.zsh:240` — Removed `bindkey '^E' fm-widget`
2. `zsh/zbindings.zsh:70` — Added `bindkey '^E' fm-widget` after all other custom bindings

### Files modified
- `zsh/zfunctions.zsh`
- `zsh/zbindings.zsh`

## 2026-03-11 — Add shell nesting tree alias

### Summary
Added `stree` alias to show the shell nesting depth as a process ancestor chain (e.g. `systemd → init-systemd → zsh → zsh`).

### Steps taken
1. `zsh/zalias.zsh:65` — Added `stree` alias using `pstree -s $$` with sed/awk pipeline to extract and join process names with `→`

### Files modified
- `zsh/zalias.zsh`

## 2026-03-11 — Restore git lg with fzf + batcat preview

### Summary
Replaced the tab-delimited hidden-column `lg` alias (which broke graph visualization) with the original clean graph format piped through fzf. The short hash is extracted via regex from the visible line for the batcat diff preview.

### Steps taken
1. `git/.gitconfig:82` — Replaced `lg` alias: removed `%x09`/`%H` hidden columns and `--delimiter`/`--with-nth` fzf flags; added `--no-sort --reverse` and `grep -oP` hash extraction for preview; dropped `batcat --language=diff` in favor of `git show --color=always` so commit message text is visible

### Files modified
- `git/.gitconfig`

## 2026-03-11 — Fix ctrl+e in fm() file manager

### Summary
`ctrl-e` in `fm()` wasn't working because `become()` doesn't function when fzf's stdin is a pipe. Replaced `become()` markers (`__EDIT__`, `__CD__`) with fzf's `--expect` flag, which outputs the pressed key on the first line. Also fixed preview path to use the absolute `$dir` path.

### Steps taken
1. `zsh/zfunctions.zsh:206-218` — Replaced `become()` binds with `--expect='ctrl-e,ctrl-x'` and parse key/file from output
2. `zsh/zfunctions.zsh:220-234` — Updated selection handling to check `$key` instead of `__EDIT__`/`__CD__` prefixes
3. `zsh/zfunctions.zsh:210` — Fixed preview to use absolute path `$dir/{}` with `2>/dev/null`

### Files modified
- `zsh/zfunctions.zsh`

## 2026-03-11 — Improve `git addm` with status indicators

### Summary
Replaced `git ls-files` with `git status --short` in the `addm` alias so fzf shows status indicators (` M`, `??`, ` D`) next to filenames. Removed duplicate `ia` alias that did the same thing without `xargs -r`.

### Steps taken
1. `git/.gitconfig:44` — Replaced `addm` alias to use `git status --short | grep -v '^[MADRC]'` pipeline with `--nth 2..` and `awk '{print $NF}'`
2. `git/.gitconfig:76` — Removed duplicate `ia` alias and its comment

### Files modified
- `git/.gitconfig`

## 2026-03-11 — Fix `:Files` searching entire filesystem

### Summary
Added `FZF_DEFAULT_COMMAND` using `fdfind` so vim's `:Files` (fzf.vim) lists files from cwd instead of traversing the entire filesystem. Uses the same flags as `FZF_CTRL_T_COMMAND` (hidden, follow, excludes .venv/.git/node_modules).

### Steps taken
1. `zsh/zexports.zsh:21-28` — Added `FZF_DEFAULT_COMMAND` export before `FZF_CTRL_T_COMMAND`

### Files modified
- `zsh/zexports.zsh`

## 2026-03-11 — Install fzf from git (apt version too old for fzf.vim)

### Summary
Replaced apt `fzf` (v0.44.1) with git-based install to `~/.fzf` (v0.70.0). fzf.vim requires 0.56.0+. Updated all paths: vim rtp, zsh completions/keybindings, and PATH.

### Steps taken
1. `req.sh:51-55` — Replaced `check_package fzf` with git clone + `install --bin`
2. `vim/vimrc:24` — Changed rtp from `/usr/share/doc/fzf/examples` to `~/.fzf`
3. `zsh/.zshrc:10-11` — Changed fzf source paths from apt to `~/.fzf/shell/`
4. `zsh/.zshrc:62` — Added `$HOME/.fzf/bin` to PATH

### Files modified
- `req.sh`
- `vim/vimrc`
- `zsh/.zshrc`

## 2026-03-11 — Add fzf.vim plugin with leader mappings

### Summary
Added fzf integration to vim using the native pack system and fzf.vim plugin. Configured runtime path, layout, and 6 leader mappings for Files, Buffers, Rg, Commits, GFiles?, and BLines.

### Steps taken
1. `vim/vimrc:22-33` — Added fzf runtime path, layout config, and 6 leader mappings after the bundles block
2. `readme.md` — Added "Fzf (fzf.vim)" subsection under Vim section listing all new bindings

### Files modified
- `vim/vimrc`
- `readme.md`

## 2026-03-11 — Add comments to gitconfig aliases and document in readme

### Summary
Added inline comments to the 5 uncommented git aliases (`ia`, `ie`, `id`, `is`, `lg`) in `.gitconfig`. Added a "Git aliases (git config)" subsection to `readme.md` listing all 20 gitconfig aliases grouped by purpose.

### Steps taken
1. Added descriptive comments above each uncommented alias in `git/.gitconfig` (lines 75-79)
2. Inserted a new "Git aliases (git config)" block in `readme.md` after the zsh Git section, with aliases grouped into Staging, Browsing, Editing, Cleanup, and Workflow

### Files modified
- `git/.gitconfig`
- `readme.md`

## 2026-03-11 — Replace tably with lightweight git lg alias

### Summary
Removed the ~95-line `tably` bash script and its support aliases (`delim`, `tre`, `tre-col`) from `git/.gitconfig`. Replaced with a single `lg` alias using git's native `%<()` / `%>()` padding for alignment — no external tools needed.

### Steps taken
1. Removed `delim`, `tre`, `tre-col`, and `tably` aliases (lines 79-176)
2. Added `lg` alias with `--all --graph --decorate=short --color` and fixed-width format specifiers

### Files modified
- `git/.gitconfig`

## 2026-03-11 — Configure git tably alias

### Summary
Added `delim`, `tre`, and `tre-col` aliases to `git/.gitconfig` so the existing `tably` script has working inputs. `git tably tre` now shows an aligned table with graph, hash, relative date, refs, and subject columns.

### Steps taken
1. Inserted `delim = ^`, `tre` (log format with `^` separators), and `tre-col = 3` after the `is` alias, before `tably`

### Files modified
- `git/.gitconfig`

## 2026-03-11 — Add shift+up/down half-page scroll for fzf preview

### Summary
Added `shift-up:preview-half-page-up` and `shift-down:preview-half-page-down` bindings to `FZF_DEFAULT_OPTS` for global fzf preview scrolling.

### Steps taken
1. Added two `--bind` lines to `FZF_DEFAULT_OPTS` in `zsh/zexports.zsh` (after existing ctrl-v bind)

### Files modified
- `zsh/zexports.zsh`

## 2026-03-11 — Add git+fzf functions: glog, gbr, ggrep, gconflict

### Summary
Added four interactive git+fzf functions: `glog` (commit log browser, copies hash), `gbr` (branch switcher sorted by recent), `ggrep` (pickaxe search across history), and `gconflict` (conflict file navigator with vim opener).

### Steps taken
1. Appended `glog()`, `gbr()`, `ggrep()`, `gconflict()` after the existing `gwtd()` block in `zsh/zfunctions.zsh`
2. Added entries to the Git subsection in `readme.md`

### Files modified
- `zsh/zfunctions.zsh`
- `readme.md`

## 2026-03-11 — Add buffer/window/tab navigation summary to readme

### Summary
Added a "Navigation concepts" subsection under the Vim section in `readme.md`, covering jump list (`Ctrl+O`/`Ctrl+I`), buffer/split/tab navigation, and useful commands (`:ls`, `:tabe`).

### Steps taken
1. Inserted "Navigation concepts" block after the existing "Splits / Navigation" custom mappings in `readme.md`

### Files modified
- `readme.md`

## 2026-03-11 — Readme cleanup & sync

### Summary
Rewrote `readme.md` to reflect the actual dotfiles configuration. Removed generic vim cheatsheet (~340 lines) and moved it to `misc/cheats.md`. Added all current aliases, functions, keybindings, fzf opts, and tmux bindings. Removed dead references (CRTLL/CRTLR, NERDTree, tcomment, modeline).

### Steps taken
1. Updated title from "2024" to "2025", tightened intro
2. Expanded zsh aliases/functions from 8 entries to ~50, grouped by purpose
3. Fixed keyboard section: removed stale CRTLL/CRTLR, added Ctrl+K, Ctrl+F, Ctrl+B, Ctrl+E, Alt+S, menu hjkl
4. Added FZF_DEFAULT_OPTS bindings (?, Ctrl+A/Y/E/V)
5. Rewrote tmux section to match actual `tmux.conf` (fixed rotate, resize, added space/bspace/enter/Alt+arrows/copy-mode/etc.)
6. Replaced ~340-line generic vim tutorial with focused custom bindings reference
7. Removed dead plugin sections (NERDTree, tcomment, modeline)
8. Appended generic vim cheatsheet to `misc/cheats.md` under `# Vim` heading

### Files modified
- `readme.md`
- `misc/cheats.md`

## 2026-03-11 — Prompt & colors cleanup

### Summary
Cleaned up PROMPT readability, removed dead code in zvcs.zsh, fixed TERM export, removed BSD-only LSCOLORS, and reformatted FZF_DEFAULT_OPTS.

### Steps taken
1. `zsh/.zshrc:50` — Broke single-line PROMPT into readable multi-line assignments, removed redundant `%{...%}` wrappers
2. `zsh/zvcs.zsh` — Removed duplicate `check-for-changes`, removed `unstagedstr`/`stagedstr` (rely on hook indicators), removed `%c%u` from format string, removed dead `+vi-outgoing()` function, added spaces between VCS indicators via array join, fixed `pulls` branch detection using `git rev-parse --abbrev-ref HEAD`, cleaned up `%{%f%}` to `%f`
3. `zsh/zexports.zsh:3-5` — Made TERM conditional on TMUX, removed BSD-only LSCOLORS
4. `zsh/zexports.zsh:40` — Broke FZF_DEFAULT_OPTS into multiline string

### Files modified
- `zsh/.zshrc`
- `zsh/zvcs.zsh`
- `zsh/zexports.zsh`

## 2026-03-10 — Fix PROMPT_TIMER not disabling

### Summary
Stale RPROMPT (e.g. `3s`) persisted after disabling PROMPT_TIMER because `_timer_precmd` returned early without clearing it.

### Steps taken
1. `zsh/zfunctions.zsh:55-60` — Made `_timer_precmd` actively clear `RPROMPT` and `timer` when disabled instead of just returning
2. `zsh/zfunctions.zsh:70` — Added `unset timer` in the `timer()` disable branch

### Files modified
- `zsh/zfunctions.zsh`

## 2026-03-10 — Add productivity features: proj, worktree helpers, Docker aliases, btop, health check

### Summary
Added 5 productivity features: project directory jumper (`proj`), git worktree helpers (`gwt`, `gwta`, `gwtd`), Docker aliases, btop alias, and a health check script.

### Steps taken
1. `zsh/zfunctions.zsh` — Appended `proj()` (fzf over ~/prj with git status preview), `gwt()` (fzf worktree selector), `gwta()` (fzf branch picker for worktree add), `gwtd()` (fzf worktree remove)
2. `zsh/zalias.zsh` — Appended Docker aliases (`dk`, `dkc`, `dkps`, `dklog`, `dksh`) and `top='btop'`
3. `check.sh` — New health check script validating symlinks, required tools, and config directories

### Files modified
- `zsh/zfunctions.zsh`
- `zsh/zalias.zsh`
- `check.sh` (new)

## 2026-03-10 — Make PROMPT_TIMER respect env var

### Summary
Changed `PROMPT_TIMER=0` to `PROMPT_TIMER=${PROMPT_TIMER:-0}` so the variable can be set externally (e.g., `PROMPT_TIMER=1 zsh`) while still defaulting to off.

### Steps taken
1. `zsh/.zshrc:51` — Replaced hardcoded assignment with parameter expansion default

### Files modified
- `zsh/.zshrc`

## 2026-03-10 — Make prompt timer toggleable

### Summary
Wrapped the elapsed-time timer (RPROMPT) behind a `PROMPT_TIMER` variable and added a `timer` toggle function.

### Steps taken
1. `zsh/zfunctions.zsh:50-51,54-55` — Added `[[ "$PROMPT_TIMER" != 1 ]] && return` guard to `preexec` and `_timer_precmd`
2. `zsh/zfunctions.zsh:63-70` — Added `timer()` toggle function that flips `PROMPT_TIMER` between 0 and 1
3. `zsh/.zshrc:51` — Added `PROMPT_TIMER=1` default (enabled by default)

### Files modified
- `zsh/zfunctions.zsh`
- `zsh/.zshrc`

## 2026-03-10 — Dotfiles improvement round 2: bugs, dead code & practical fixes

### Summary
Follow-up cleanup fixing the `precmd()` override bug, dead key bindings, duplicate setopts, macOS-only tmux copy, unsafe temp dir usage, and unquoted variable.

### Steps taken

**Bugs & correctness:**
1. `zsh/zvcs.zsh:9` — Replaced `precmd() { vcs_info }` with `precmd_functions+=(vcs_info)` to avoid being overridden
2. `zsh/zfunctions.zsh:54` — Extracted timer logic into `_timer_precmd()`, appended via `precmd_functions+=()` so both hooks run
3. `zsh/zbindings.zsh:18-19` — Removed dead `key[CRTLL]`/`key[CRTLR]` bindings (never populated, Ctrl+L/R already handled by escape sequences on lines 39-40)

**Improvements:**
4. `zsh/.zshrc:27-29` — Removed duplicate `AUTO_LIST`, `AUTO_MENU`, `ALWAYS_TO_END` setopts; moved `AUTO_LIST`/`AUTO_MENU` to `zsh/zcompletion.zsh` where `ALWAYS_TO_END` already lived
5. `tmux/tmux.conf:99,103` — Replaced macOS-only `reattach-to-user-namespace pbcopy` with `xclip -selection clipboard` (matches WSL/Linux setup)
6. `soft.sh:55-59` — Replaced unsafe `mkdir tmp && cd` with `mktemp -d` + cleanup
7. `req.sh:14` — Quoted `$PKG` in `apt-get install "$PKG"`

**Skipped:** Duplicate PATH in `.zshrc:58` — `.zprofile` was already deleted in round 1, so the duplicate is already gone.

### Files modified
- `zsh/zvcs.zsh`
- `zsh/zfunctions.zsh`
- `zsh/zbindings.zsh`
- `zsh/.zshrc`
- `zsh/zcompletion.zsh`
- `tmux/tmux.conf`
- `soft.sh`
- `req.sh`

## 2026-03-10 — Dotfiles cleanup: fix 23 issues from review

### Summary
Applied all fixes from the dotfiles review covering bugs, redundancies, and security/hygiene issues.

### Steps taken

**Bugs fixed:**
1. Removed duplicate bun exports in `zsh/.zshrc` (lines 84-86)
2. Removed `setopt CORRECT` that was immediately unset in `zsh/.zshrc`
3. Removed duplicate `setopt AUTOCD` in `zsh/.zshrc`
4. Removed duplicate `TERM` export in `zsh/zexports.zsh` (kept `screen-256color`)
5. Removed duplicate `PAGER` export in `zsh/zexports.zsh` (kept `less -SXR`)
6. Removed duplicate `incsearch` in `vim/vimrc`
7. Removed duplicate `autowrite`/`autoread` in `vim/vimrc`
8. Removed duplicate `laststatus` in `vim/vimrc` (kept with statusbar config)
9. Removed duplicate C-hjkl mappings in `vim/vimrc`
10. Fixed typo `debb` -> `deb` in `soft.sh:70`
11. Fixed missing space `uname-m` -> `uname -m` in `req.sh:34`
12. Fixed `check_package` to use `dpkg -l | grep "^ii"` in `req.sh`
13. (batcat/bat already handled via alias — no change needed)
14. Fixed swapped cursor shapes in `zsh/zfunctions.zsh` (block=normal, bar=insert)
15. Replaced `pbcopy` with `xclip -selection clipboard` in `zsh/zexports.zsh`
16. Fixed `--peview` -> `--preview` typo in `git/.gitconfig:75`

**Redundancies removed:**
17. Deleted empty duplicate `zsh/zprofile` (kept `zsh/.zprofile`)
18. Removed duplicate `backspace` setting in `vim/vimrc` (kept explicit `indent,eol,start`)
19. Removed commented-out alias block in `git/.gitconfig` (lines 128-150) and dead github/gitjour sections
20. Trimmed `.gitignore` from 139-line Node.js template to dotfiles-relevant entries

**Security/Hygiene:**
21. Fixed `req.sh` curl-pipe-sudo ordering and added review note
22. Replaced deprecated `GREP_OPTIONS` with `grep` alias in `zsh/zalias.zsh`
23. Replaced `eval "$selected_command"` with `${(z)selected_command}` in `zsh/zfunctions.zsh`

### Files modified
- `zsh/.zshrc`
- `zsh/zexports.zsh`
- `zsh/zalias.zsh`
- `zsh/zfunctions.zsh`
- `vim/vimrc`
- `req.sh`
- `soft.sh`
- `git/.gitconfig`
- `.gitignore`
- `zsh/zprofile` (deleted)

## 2026-03-10 — Dotfiles improvement round: bugs & correctness

### Summary
Fixed 6 bugs and 1 improvement across vim, zsh, and req.sh.

### Steps taken
1. `vim/vimrc:108` — Changed `clipboard=unnamed` to `clipboard=unnamedplus` (correct for X11/Wayland)
2. `vim/vimrc:221` — Fixed typo `BufNEwFile` → `BufNewFile`
3. `req.sh:59` — Fixed symlink target `zsh/zprofile` → `zsh/.zprofile`
4. `zsh/zalias.zsh:1` — Moved `eval "$(rgrc --aliases)"` inside the `$+commands[rgrc]` guard
5. `zsh/zalias.zsh:41` — Changed `grep --color=always` → `grep --color=auto` (prevents broken pipes)
6. `zsh/zvcs.zsh:45` — Replaced hardcoded `origin/main` with `@{upstream}` for outgoing commit count
7. `zsh/zfunctions.zsh:242` — Replaced `history -n 1` with `fc -l 1` for full SSH history in fssh

### Files modified
- `vim/vimrc`
- `req.sh`
- `zsh/zalias.zsh`
- `zsh/zvcs.zsh`
- `zsh/zfunctions.zsh`

## 2026-03-10 — Fix cursor shapes per user preference

### Summary
Changed vi command mode cursor to steady underline (`\e[4 q`) instead of blinking bar. Block cursor remains default for insert mode.

### Steps taken
1. Updated `zsh/zfunctions.zsh:20` — changed vicmd escape code from `\e[5 q` to `\e[4 q`

### Files modified
- `zsh/zfunctions.zsh`

## 2026-09-29 — Fix vimrc defects listed in vim.md

- Move comments off the `,v`/`,h` mappings: trailing text was part of the right-hand side.
- Make the status line mode lookup safe: real `<C-v>`/`<C-s>` keys plus `get()` fallback, avoiding E716 in block modes.
- Move `set nocompatible` to the top of `vim/vimrc` so it no longer resets earlier options.
- Put the reload autocommand in `vimrc_reload` augroup and match `vimrc` as well as `.vimrc`.
- Remove unused `s:SID_PREFIX`; guard `,r` on `:RunInInteractiveShell` and `NERDTreeIgnore` on `:NERDTree`.
- Drop the fixed items from the Improvements section of `vim/vim.md`.
- Set Python to 4 spaces via `FileType python` (PEP 8, ruff/black), lower `ttimeoutlen` to 10 and `timeoutlen` to 500, and convert recursive maps (`jj`, `_$`, `_=`, `,ev`, `,V`, `gn/gp/gd`, `,i`) to `noremap` forms.
- Free `<Tab>` in Normal mode (it equals `<C-i>`, jump-forward): split cycling moved to `,w`/`,W`; document the jumplist motion in `vim/vim.md`.
- Replace `FocusLost :wa` with `silent! wall` in an augroup and enable `undofile` in `~/.vim/undo`: with no backup or swap files, undo history is the only recovery path.
- Line moves: `,j`/`,k` (Normal) and `J`/`K` (Visual); `<C-j>/<C-k>` now only navigate splits and `Alt` mappings are gone (unreliable under WSL).
- Keep `,` as leader and restore reverse-find on `\`; `,o` now runs only a visual selection through `bash`; markdown spell is `setlocal` via `FileType`; `cursorline` set at startup in an augroup; fix `<F3>` comment.
- Rebuild `vim/vim.md`: it had been duplicated by a faulty edit.
- Group remaining autocommands in `ft_settings`, `ui` and `fzf_mappings` augroups so re-sourcing is idempotent; define fzf mappings on `VimEnter` only when `:Files` exists and add `~/.fzf` to `runtimepath` only when it exists.
- Document every `<Leader>` mapping in a table in `vim/vim.md`, with mode, underlying command and behavior.
## 2026-12-06

- Add `recipes/login-screen` to set a plain black LightDM greeter (no image, avatar or icons) through the existing lightdm-gtk-greeter config; no new package, because the current greeter already supports it.
- Back up the original greeter config as `.orig` on first install so the change can be undone.
- Fix i3 config bugs: `XF86MonBrighnessDown` typo, `$w3` typo, `$refresh_i3status` defined after use, and an unused `$bg-color` with a stray `=`.
- Switch i3 brightness keys from `xbacklight` to `brightnessctl`, which `recipes/scripts/i3wm.sh` already installs, because `xbacklight` fails on many modern drivers.
- Add i3 locking: `$mod+Escape`, a lock entry in the system mode, and `xss-lock` with a 10-minute idle timeout so the screen locks on suspend and on idle.
- Add i3 behavior options (auto back-and-forth, 2 px borders, smart edge borders, no focus follows mouse). Remove the duplicate `$mod+Shift+c` terminal binding.
- Replace the plain greeter with a custom GTK theme `ascii-black` (black background, white text, 1 px white borders, no rounded corners, JetBrains Mono 20 pt, inverted colors on focus) to get a terminal look; the greeter config has no text color or border options, so a theme is the only way.
- `recipes/login-screen.sh` now also installs the theme to `/usr/share/themes/ascii-black`.
- Switch `$mod+Return` from urxvt to kitty (already installed) to try a modern terminal with color emoji support; add a minimal `misc/.config/kitty/kitty.conf` (JetBrains Mono 14).
- Add an i3 startup layout: `herdr` in a kitty window on workspace 1 and two kitty windows on workspace 4, placed by `assign` on window class (`herdr`, `term-ws4`), because `assign` is stable across startup timing.
- Update `recipes/scripts/i3wm.sh`: add the packages the new i3 config needs (`xss-lock`, `x11-xserver-utils`, `kitty`, `fonts-noto-color-emoji`, `fonts-font-awesome`) and symlink the i3, i3status and kitty configs from the repo, so the live config cannot drift from the repo again. An existing real directory is kept as `.orig`.
- Fix i3status battery: use `battery all` instead of `battery 1`, because this machine has only `BAT0` and the bar showed nothing for the battery.
- Add `eDP1` as a fallback output for workspaces 1 to 3 so they stay visible without the `DP1-1` monitor; raise the volume key step from 1 to 5% because 1 step was too slow.
- Remove `misc/i3_config.sh` (replaced by the symlinks in `recipes/scripts/i3wm.sh`) and rewrite `recipes/scripts/fonts.sh`: the quoted `"~/tmp"` created a literal `~` directory, so use `mktemp -d` and clean up on exit.
- Replace dmenu with rofi as the i3 launcher: `$mod+d` apps, `$mod+Shift+d` commands, `$mod+Tab` windows. A rofi theme (`misc/.config/rofi/ascii.rasi`) matches the black and white style of the login screen; `drun` lists only real applications, unlike `dmenu_run`, which lists every executable in `$PATH`.
- Link `rofi` config in `recipes/scripts/i3wm.sh`.
- Add kitty font size keys `ctrl+plus`, `ctrl+minus` (1 pt step) and `ctrl+0` (reset): the old urxvt `font-size` extension used `ctrl+plus` and `ctrl+minus`, but kitty defaults need `ctrl+shift+equal`, `ctrl+shift+plus` or `ctrl+shift+minus`, and on the Spanish layout shift+plus gives `*` and `=` needs shift+0, so the defaults do not fire.
- Fix rofi colors: the theme was never loaded because `@import` in `config.rasi` did not replace the default theme, so use `@theme "ascii"` with the file in `rofi/themes/`. Also fix the selected-row selector (`element selected.normal`) and make `element-text` inherit its colors; the old `element selected` selector matched nothing.
- Raise rofi font from JetBrains Mono 14 to 18 for readability on the 2560x1440 screen.
- Add `$mod+b` to launch Google Chrome, the default browser, which `assign` already places on workspace 3.
- Save autorandr, flameshot, htop, mc, gtk-3.0 and mimeapps.list under `misc/.config`, next to the i3, kitty and rofi configs, so one repo restores the desktop setup. Tokens and state (Code, google-chrome, gh, herdr, pulse, dconf, brightness) stay out.
- Add `recipes/scripts/config.sh` to symlink every entry of `misc/.config` to `~/.config`, and call it from `i3wm.sh`, so the link logic exists once.
- Add `recipes/gpu.sh` to force the Xorg `modesetting` driver on the Intel HD 620: the legacy `xserver-xorg-video-intel` driver asks for the `i965` Mesa driver, which Mesa 25 no longer ships, so X falls back to software GL (llvmpipe). kitty then renders on the CPU and used 100% of it, which made it feel slower than urxvt.
- Replace the `$mod+Shift+e` letter mode with a rofi power menu (`rofi/powermenu.sh`): a visible list, and a yes/no confirmation before logout, reboot and poweroff, because those ran immediately on one key press. The old mode stays on `$mod+Shift+Escape` as a fallback that does not depend on rofi.
- Add a rofi quick settings menu on `$mod+Shift+s` (`rofi/settings.sh`: wifi via nmcli, bluetooth via bluetoothctl, audio via pavucontrol, display via autorandr profiles); the scripts live in the rofi config directory so `config.sh` links them with it.
- Start `dunst` at login and bind `$mod+Print` to `flameshot gui`; both were installed but unused.
- Fix `recipes/gpu.sh`: a plain `Device` section only became a secondary GPU device, so X still drove the screen with the intel driver (log: `intel(0): SNA initialized`, `DRISWRAST`) and kitty stayed on llvmpipe. Use an `OutputClass` that matches the `i915` kernel driver, as the stock `10-amdgpu.conf` does.
- Add `recipes/system-fixes.sh` to apply the boot-check fixes in one run: make the unreachable NFS share on-demand (`noauto,x-systemd.automount,x-systemd.mount-timeout=10,nofail`) because `auto` delayed every boot by 90 s, redo the GPU config, free disk space (apt cache, journal) because root was 94% full, and install the icon theme dunst warns about. It needs sudo, so it is run by hand.

## 2026-12-25

- Replace the `o` alias (`cmd.exe /c start`) with a function in `zsh/zfunctions.zsh`: it uses `cmd.exe /c start` on WSL and `xdg-open` (detached) on Linux. An alias cannot pick a command by platform, and `cmd.exe` does not exist on native Linux hosts.
