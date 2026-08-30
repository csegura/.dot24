
source ${HOME}/.dotfiles/zsh/zfunctions.zsh
source ${HOME}/.dotfiles/zsh/zalias.zsh
source ${HOME}/.dotfiles/zsh/zcompletion.zsh
source ${HOME}/.dotfiles/zsh/zvcs.zsh
source ${HOME}/.dotfiles/zsh/zexports.zsh
source ${HOME}/.dotfiles/zsh/zbindings.zsh

# Enable fzf
load_file ~/.fzf/shell/completion.zsh
load_file ~/.fzf/shell/key-bindings.zsh

# Basic zsh stuff 
load_file /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
load_file /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Zoxide (aka z)
eval "$(zoxide init zsh)"

# Navigation
setopt AUTO_CD              # Go to folder path without using cd.
setopt AUTO_PUSHD           # Push the old directory onto the stack on cd.
setopt PUSHD_IGNORE_DUPS    # Do not store duplicates in the stack.
setopt PUSHD_SILENT         # Do not print the directory stack after pushd or popd.
setopt CDABLE_VARS          # Change directory to a path stored in a variable.
setopt EXTENDED_GLOB        # Use extended globbing syntax.

unsetopt BEEP               # Disable beeps
unsetopt CORRECT		 	      # Disable corrector
setopt MONITOR              # Enable job control

# History
HISTSIZE=100000
SAVEHIST=100000
HISTFILE=~/.cache/zsh/history
setopt appendhistory

setopt EXTENDED_HISTORY          # Write the history file in the ":start:elapsed;command" format.
setopt SHARE_HISTORY             # Share history between all sessions.
setopt HIST_EXPIRE_DUPS_FIRST    # Expire a duplicate event first when trimming history.
setopt HIST_IGNORE_DUPS          # Do not record an event that was just recorded again.
setopt HIST_IGNORE_ALL_DUPS      # Delete an old recorded event if a new event is a duplicate.
setopt HIST_FIND_NO_DUPS         # Do not display a previously found event.
setopt HIST_IGNORE_SPACE         # Do not record an event starting with a space.
setopt HIST_SAVE_NO_DUPS         # Do not write a duplicate event to the history file.
setopt HIST_VERIFY               # Do not execute immediately upon history expansion.
setopt BANG_HIST                 # Treat '!' specially

# show colors
# for code in {000..255}; do print -P -- "$code: %F{$code}Color%f"; done
PROMPT=""
PROMPT+="%F{green}%n%f"            # username
PROMPT+="@"
PROMPT+="%F{cyan}%m%f "            # hostname
PROMPT+="%F{yellow}%~%f"           # path
PROMPT+='${vcs_info_msg_0_}'       # git info
PROMPT+="%(?.%F{green}.%F{red})%# %f"
PROMPT_TIMER=${PROMPT_TIMER:-0}

# load custom .dircolors
eval "$(dircolors ~/.dotfiles/misc/.dircolors )"

export PATH="$HOME/.fzf/bin:$PATH:/usr/sbin:/home/romheat/.local/bin"

export NVM_DIR="$HOME/.nvm"
# Lazy-load nvm: only sourced on first use (saves ~200ms startup)
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  nvm()  { unset -f nvm node npm npx; . "$NVM_DIR/nvm.sh"; nvm "$@" }
  node() { unset -f nvm node npm npx; . "$NVM_DIR/nvm.sh"; node "$@" }
  npm()  { unset -f nvm node npm npx; . "$NVM_DIR/nvm.sh"; npm "$@" }
  npx()  { unset -f nvm node npm npx; . "$NVM_DIR/nvm.sh"; npx "$@" }
fi

if is_wsl; then
  # ensure sudo apt install -y wslu
  if ! command -v wslview >/dev/null 2>&1; then
    echo "wslu not found."
  fi
  export DISPLAY=:0
  export BROWSER=/usr/bin/wslview
fi

export PATH="$HOME/.local/bin:$PATH"

# bun completions
[ -s "/home/romheat/.bun/_bun" ] && source "/home/romheat/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
# Always guard PATH additions like this — check the dir exists before adding it
[ -d "$BUN_INSTALL" ] && export PATH="$BUN_INSTALL/bin:$PATH"

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# opencode
[ -d "$HOME/.opencode/bin" ] && export PATH="$HOME/.opencode/bin:$PATH"
