autoload -U compinit
# Rebuild completion cache at most once per day for faster startup
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit
  touch "${ZDOTDIR:-$HOME}/.zcompdump" 2>/dev/null
else
  compinit -C
fi
zmodload -i zsh/complist

# `make <TAB>`: list targets with their `## description` comment (same
# convention `mk()` in zfunctions.zsh reads), falling back to the bare
# name when a target has none. Bound explicitly via `compdef` (not via
# fpath+autoload) because Ubuntu's zsh ships a precompiled digest
# (/usr/share/zsh/functions/Completion/Unix.zwc) covering the system
# `_make` — digests take priority over a same-named plain-text function
# file placed earlier in fpath, so shadowing by filename doesn't work;
# binding a distinctly-named function via compdef sidesteps that entirely.
_make_target_completion() {
  setopt local_options extended_glob

  local -a files=(Makefile makefile GNUmakefile)
  local file
  for file in $files; do
    [[ -r $file ]] && break
    file=''
  done

  [[ -z $file ]] && return 1

  local -a targets
  local line name desc
  while IFS= read -r line; do
    if [[ $line == ([a-zA-Z0-9_-]##):*'##'* ]]; then
      name=${line%%:*}
      desc=${line#*'##'}
      desc=${desc## }
      targets+=("${name}:${desc}")
    elif [[ $line == ([a-zA-Z0-9_-]##):* ]]; then
      name=${line%%:*}
      targets+=("${name}")
    fi
  done < $file

  _describe -t make-targets 'make target' targets
}
compdef _make_target_completion make

setopt AUTO_LIST
setopt AUTO_MENU
setopt ALWAYS_TO_END
setopt COMPLETE_IN_WORD

# Enable completion caching, use rehash to clear
zstyle ':completion::complete:*' use-cache on
zstyle ':completion::complete:*' cache-path ~/.cache/zsh/$HOST

# Fallback to built in ls colors
zstyle ':completion:*' list-colors ''

# Make the list prompt friendly
zstyle ':completion:*' list-prompt '%SAt %p: Hit TAB for more, or the character to insert%s'

# Make the selection prompt friendly when there are a lot of choices
zstyle ':completion:*' select-prompt '%SScrolling active: current selection at %p%s'

# Add simple colors to kill
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'

# list of completers to use
#zstyle ':completion:*::::' completer _expand _complete _ignored _approximate
#zstyle ':completion:*' menu select=1 _complete _ignored _approximate
zstyle ':completion:*' completer _extensions _complete _approximate
zstyle ':completion:*' menu select

zstyle ':completion:*:*:*:*:descriptions' format '%F{green}-- %d --%f'

# insert all expansions for expand completer
# zstyle ':completion:*:expand:*' tag-order all-expansions
 
# match uppercase from lowercase
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
 
# offer indexes before parameters in subscripts
zstyle ':completion:*:*:-subscript-:*' tag-order indexes parameters

# formatting and messages
zstyle ':completion:*' verbose yes
#zstyle ':completion:*:descriptions' format '%B%d%b'
#zstyle ':completion:*:messages' format '%d'
#zstyle ':completion:*:warnings' format 'No matches for: %d'
#zstyle ':completion:*:corrections' format '%B%d (errors: %e)%b'
#zstyle ':completion:*' group-name ''

# all pids
zstyle ':completion:*:processes' command 'ps -fo pid,user,%cpu,%mem,stat,tty,command'
 
# ignore completion functions (until the _ignored completer)
zstyle ':completion:*:functions' ignored-patterns '_*'
zstyle ':completion:*:scp:*' tag-order files users 'hosts:-host hosts:-domain:domain hosts:-ipaddr"IP\ Address *'
zstyle ':completion:*:scp:*' group-order files all-files users hosts-domain hosts-host hosts-ipaddr
zstyle ':completion:*:ssh:*' tag-order users 'hosts:-host hosts:-domain:domain hosts:-ipaddr"IP\ Address *'
zstyle ':completion:*:ssh:*' group-order hosts-domain hosts-host users hosts-ipaddr
zstyle '*' single-ignored show
