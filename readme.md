# 2026 Config files

Minimal dotfiles setup — zsh, vim, tmux, fzf — with as few third-party tools as possible.

## zsh

### Functions / Aliases

```
Navigation
  reload        Reload zshrc
  d             dirs -v
  1-9           cd +N (directory stack)
  cz            Zoxide fzf jumper
  proj          Project jumper (~/prj)
  fm            qfm file manager, fm_fzf if qfm is not installed (Ctrl+E)
  fm_fzf        fzf file manager

Files
  l             ls -al
  ls            ls -Fh
  ll            ls -GFhl
  lh            ls -d .* (hidden only)
  lsd           ls -aFhlG
  lt            Files modified today
  ltd           Files & dirs modified today
  lnew          Three newest files
  lso           ls with octal permissions
  fd            fdfind
  bat           batcat with colors
  vf            vim $(fzf --multi)

Info
  ips           Private IPs
  ipp           Public IP
  openports     lsof TCP listeners
  opp           netstat -tulanp
  hf            Heavy files (top 15)
  cpu           CPU usage %
  mem           Memory usage %
  inspect       Process info by PID or name

Git
  gs            git status -sb
  gl            git log (graph, short)
  gdiff         git diff with batcat
  gwt           Worktree switcher (fzf)
  gwta          Worktree add (fzf branch)
  gwtd          Worktree remove (fzf)
  glog          fzf commit log (copies hash)
  gbr           fzf branch switcher
  ggrep TERM    fzf search commits by content
  gconflict     fzf conflict file opener

Git aliases (git config)
  Staging
    addm          Fuzzy add modified files
    addmp         Fuzzy add modified files (patch)
    ia            Fuzzy add modified/untracked

  Browsing
    cb            Fuzzy checkout branch
    cs            Fuzzy apply stash
    is            Fuzzy show commit
    lg            Graph log (aligned columns)
    today         Today's commits
    yesterday     Yesterday's commits

  Editing
    edit          Fuzzy edit modified files
    ie            Fuzzy edit modified/untracked
    id            Fuzzy diff modified/untracked

  Cleanup
    db / Db       Fuzzy delete branch (safe / force)
    dm            Delete merged branches
    ds            Fuzzy delete stash
    resetm        Fuzzy unstage files

  Workflow
    append        Amend last commit (all changes)
    fixup         Fuzzy fixup commit
    frb           Fetch + rebase on default branch
    main          Checkout origin/main
    undo          Soft reset last commit

Processes
  killport N    Kill process on port N
  kport [N]     fzf kill by port (ss)
  fkill         fzf kill any process
  showlog N     Tail log of process on port N

Network
  fssh          fzf SSH/SCP history

Docker
  dk            docker
  dkc           docker compose
  dkps          docker ps (formatted)
  dklog         docker logs -f
  dksh          docker exec -it
  dki           docker-info.sh (engine, images, containers, disk)
  dkp           docker-prune.sh (safe cleanup with dry-run)

System Backup
  sbak run      Run backup now
  sbak run -n   Dry-run preview
  sbak enable   Install systemd timer (uses sudo internally)
  sbak disable  Disable timer (uses sudo internally)
  sbak status   Timer state + last snapshot dates
  sbak list     List all snapshots per source

Tools
  vman          Man pages in vim
  btail         tail -f with batcat
  pmount        Partition mount (fzf)
  man           fzf man page browser (no args)
  lcolors       Show terminal colors
  timer         Toggle command timer in RPROMPT
  bell          Ring terminal bell (chain: long_cmd; bell)
  top           btop

System
  dpkglist      Installed packages
  dpkgsearch    Search packages
  installed     dpkg -l installed
  wiki          DNS TXT lookup (wp.dg.cx)
  o             open with default app (WSL: cmd.exe start, Linux: xdg-open)

Systemd
  sc            sudo systemctl
  scs           systemctl status <unit>
  scl           List failed units
  jc            journalctl -xe
  jcf           journalctl -fu <unit> (follow)

Tailscale
  ts            tailscale
  tss           tailscale status
  tsip          tailscale ip -4
```

### Keyboard

```
History
  Ctrl+P        Previous history match
  Ctrl+N        Next history match
  Ctrl+S        Stash current line to history, clear prompt (to-history)

Movement (insert mode)
  Home          beginning-of-line
  End           end-of-line
  Insert        overwrite-mode
  Backspace     backward-delete-char
  Delete        delete-char
  Up/Down       up/down-line-or-history
  Left/Right    backward/forward-char
  PageUp        beginning-of-buffer-or-history
  PageDown      end-of-buffer-or-history
  Shift-Tab     reverse-menu-complete
  Ctrl+Left     backward-word
  Ctrl+Right    forward-word

Editing
  Alt+Backspace backwards-delete-part
  Ctrl+H        backward-delete-char
  Ctrl+Delete   kill-path-word-forward (delete to next "/" or space)
  Esc+Delete    kill-path-word (delete back to previous "/" or space)
  Alt+Delete    delete-word
  Ctrl+U        backward-kill-line
  Ctrl+K        kill-line
  Ctrl+F        forward-word
  Ctrl+B        backward-word

Widgets
  Ctrl+E        fm-widget (file manager)
  Alt+S         sudo prefix

Menu select (completion)
  h j k l       Navigate completion menu
```

### Fzf (fdfind / batcat)

```
Shell bindings
  **<Tab>       Expansion
  Ctrl+T        Files
  Ctrl+R        History
  Alt+C         Directory nav

FZF_DEFAULT_OPTS bindings
  ?             Toggle preview
  Ctrl+A        Select all
  Ctrl+Y        Copy to clipboard (xclip)
  Ctrl+E        Open in vim
  Ctrl+V        Open in code
```

### tmux

```
Prefix: Ctrl+A

Windows
  c             New window
  t / T         Next / previous window
  space         Next window
  bspace        Previous window
  n             Rename window

Panes
  s             Split horizontal
  v             Split vertical
  enter         Split horizontal (also next-layout)
  h j k l       Select pane
  a             Last pane
  q             Display panes
  C-o           Rotate windows

Layouts
  /             main-horizontal
  =             main-vertical
  *             tiled

Resize (repeatable)
  <             Resize left
  >             Resize right
  -             Resize down
  +             Resize up

No prefix
  Alt+Arrows    Select pane

Session
  R             Reload config
  X             Kill session (confirm)
  L             Clear history

Copy mode
  [             Enter copy mode
  ]             Paste buffer
  v             Begin selection (copy-mode-vi)
  y             Copy to clipboard (copy-mode-vi)
```

## Vim (custom bindings)

```
Leader: ,

Splits / Navigation
  ,v            Vertical split
  ,h            Horizontal split
  C-h/j/k/l    Navigate splits
  Tab           Cycle to next split
  Shift-Tab     Cycle to previous split
  gn            Buffer next
  gp            Buffer previous
  gd            Buffer delete

Navigation concepts
  Ctrl+O        Jump back (after gf, searches, etc.)
  (Ctrl+I / Tab jump-forward is overridden by split-cycling above —
   Tab and Ctrl+I are the same keycode in terminal vim)
  gn / gp / gd  Buffer next / prev / delete (custom)
  C-h/j/k/l    Navigate splits (custom)
  gt / gT       Next / prev tab (built-in)
  :ls           List buffers
  :tabe file    Open file in new tab

Vimrc
  ,ev           Edit vimrc (new tab)
  ,V            Reload vimrc

Editing
  jj            Escape (insert mode)
  A-Up / A-Down Move line up/down (normal)
  C-j / C-k     Move line up/down (insert/visual)
  F2            Paste toggle
  _$            Strip trailing whitespace
  _=            Reindent file

Search
  ,/            Clear search highlight
  ,i            Toggle listchars

Fzf (fzf.vim)
  ,f            Files
  ,b            Buffers
  ,rg           Ripgrep search
  ,gc           Git commits
  ,gf           Git changed files
  ,l            Buffer lines

Run
  ,r            Run interactive shell command
  ,o            Run line under cursor

Completion
  Tab           Smart complete (insert tab or C-p)
  S-Tab         Next completion (C-n)

Command
  :Sw           Save as sudo
```

## Windows Terminal

Covers `defaultProfile` (opens straight into WSL), the `Nord` color scheme
(matching `.Xdefaults`), JetBrains Mono font on the WSL profiles, and a few
custom keybindings (`alt+h/j/k/l` pane focus, alongside copy/paste/find/split).
Also sends the proper `ctrl+delete` VT sequence (`[3;5~`) explicitly —
WT's default doesn't distinguish it from plain Delete, which zsh's
`kill-path-word-forward` widget relies on to work.

Config lives at `recipes/windows-terminal/settings.json` and is the single
source of truth — the real Windows Terminal `settings.json` is symlinked to it.

**One-time setup (Windows side, PowerShell as Administrator, or with
Developer Mode enabled for a non-elevated link):**

```powershell
$distro = "Ubuntu"  # your WSL distro name, check with `wsl -l`
$target = "\\wsl$\$distro\home\romheat\.dotfiles\recipes\windows-terminal\settings.json"
$link = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
Remove-Item $link -Force  # back up first if you want to keep the current one
New-Item -ItemType SymbolicLink -Path $link -Target $target
```

`check.sh` verifies the link from the WSL side via `/mnt/c/Users/<user>/...`;
if your Windows username differs from your WSL username, set
`WT_WINDOWS_USER` before running it.

## Sync local tools to another server

`recipes/sync-local-tools.sh user@host [-i|--key KEYFILE] [-n|--dry-run] [-v|--verbose]` pushes
the personal CLI tools in `~/.local/bin` (`qnot`, `qnotes`, `qgpt`, `qgit`,
`agent-log`, `minicalc`, `miniword`, `remd`, `agent-monitor`, `agent-doc`, `qtts`, `qklau`)
plus their config files/dirs (`~/.env.qnotes`, `~/.config/{qgpt,qgit,remd,qtts,qklau}/`,
`~/.config/qklau.env`, `~/.config/.env.{minicalc,miniword}`,
`~/.config/agent-doc/.env`, `~/.local/share/{qtts,qstt}/models/`) to a target server over rsync/ssh, preserving relative paths. Missing
local files are skipped with a warning rather than failing the whole run.
`qstt`'s binary is not copied (its uv virtualenv has absolute paths); install
it on the destination from the qstt project.

`recipes/sync-agents.sh user@host [-i|--key KEYFILE] [-n|--dry-run] [-v|--verbose]` does the
same for Claude Code (`~/.claude`), Codex CLI (`~/.codex`), and herdr
(`~/.config/herdr/config.toml`) config —
`CLAUDE.md`/`settings.json`/`agents/`/`commands/`/`skills/`/`hooks/`/etc.
and `config.toml`/`hooks.json`/`rules/`/`skills/`/`memories/`. It
deliberately skips session/project history, caches, logs, installed
plugin payloads, sockets, and account/connection credentials
(`.credentials.json`, `auth.json`, `herdr-gui/connections.json`) — the
destination re-authenticates itself on first use.

`recipes/sync-extensions.sh user@host [-i|--key KEYFILE] [--no-env] [-n|--dry-run] [-v|--verbose]`
copies the Chrome extension folders (`fold_extension`, `qblock_extension`,
`qgpt_extension`, `tts_extension`, from `/mnt/e/prj/RH`, or `$EXT_SRC_DIR`) to
`~/ext/<name>/` on the target. It skips `.git`, `dist/` and `node_modules`, and
copies `.env` files unless `--no-env` is given. On the target, load each folder
once with `chrome://extensions` -> Developer mode -> Load unpacked; after a
re-sync, press the reload icon on the extension.

## GPU offload (Optimus laptops)

`recipes/scripts/gpu-offload.sh [install|uninstall]` (also listed in
`recipes/launcher.sh`) sets up NVIDIA PRIME render offload for muxless laptops where
every display output is wired to the Intel GPU. It installs `mesa-utils`,
`vulkan-tools`, `nvtop` and `ffmpeg`, creates `/usr/local/bin/prime-run`, and wraps
`google-chrome-stable`, `google-chrome`, `obs`, `vlc` and `code` (if installed) in
`/usr/local/bin` so `dmenu_run` and the terminal start them on the NVIDIA GPU.
Launchers that call `/usr/bin/<app>` directly are not offloaded. Check it with
`prime-run glxinfo -B | grep renderer` and `nvtop`.

Do not make the NVIDIA GPU the primary X11 GPU on these laptops: the NVIDIA outputs
are all disconnected, so the screens stay black (reverse PRIME needs extra `xrandr`
setup and raises power use).

## Desktop (i3)

Configs are saved in `misc/.config/`: i3, i3status, kitty, rofi, autorandr,
flameshot, htop, mc, gtk-3.0 and `mimeapps.list`.

```
bash recipes/scripts/i3wm.sh    # packages, then links the configs
bash recipes/scripts/config.sh  # only link the configs
bash recipes/gpu_lenovo_x1_carbon.sh  # Intel: use the modesetting driver (hardware GL)
bash recipes/touchpad.sh        # tap to click
```

`config.sh` symlinks every entry of `misc/.config` to `~/.config`. An existing
real file or directory is kept as `<name>.orig`, and the script stops if that
`.orig` already exists. `gpu_lenovo_x1_carbon.sh` fixes kitty rendering on the CPU (`llvmpipe`);
restart X after it.

| Key | Action |
| --- | --- |
| `$mod+Return` | kitty |
| `$mod+b` | Google Chrome |
| `$mod+d` / `$mod+Shift+d` | rofi apps / commands |
| `$mod+Tab` | rofi window switcher |
| `$mod+Shift+e` | power menu (lock, suspend, logout, reboot, poweroff) |
| `$mod+Shift+s` | quick settings (wifi, bluetooth, audio, display) |
| `$mod+Shift+Escape` | power mode without rofi (fallback) |
| `$mod+Escape` | lock screen |
| `$mod+Print` | flameshot screenshot |
| `$mod+Shift+m` / `$mod+Shift+n` | autorandr `laptop` / `external` |
| `ctrl+plus`, `ctrl+minus`, `ctrl+0` | kitty font size up, down, reset |

At i3 startup, `herdr` opens on workspace 1 and two kitty windows on workspace 4.
The screen locks on suspend and after 10 minutes idle (`xss-lock`).

## Login screen

Black and white LightDM login screen styled like a terminal: JetBrains Mono at
20 pt, white borders, no background image, no user avatar, and only the host
name and clock in the top panel. The greeter config has no text color option,
so the look comes from a GTK theme, `ascii-black`.

```
bash recipes/login-screen.sh
```

The script installs `recipes/login-screen/lightdm-gtk-greeter.conf` to
`/etc/lightdm/` and the theme from `recipes/login-screen/ascii-black/` to
`/usr/share/themes/`. It saves the original config as
`lightdm-gtk-greeter.conf.orig` once. It applies at the next login screen. To
undo, copy the `.orig` file back over `/etc/lightdm/lightdm-gtk-greeter.conf`.

## Utils

```
monitor.sh    laptopon laptopoff external all
```
