# Keyboard vi-mode
# bindkey -v
bindkey -e
export KEYTIMEOUT=10

# setup key accordingly
[[ -n "${key[Home]}"      ]] && bindkey -- "${key[Home]}"       beginning-of-line
[[ -n "${key[End]}"       ]] && bindkey -- "${key[End]}"        end-of-line
[[ -n "${key[Insert]}"    ]] && bindkey -- "${key[Insert]}"     overwrite-mode
[[ -n "${key[Backspace]}" ]] && bindkey -- "${key[Backspace]}"  backward-delete-char
[[ -n "${key[Delete]}"    ]] && bindkey -- "${key[Delete]}"     delete-char
[[ -n "${key[Up]}"        ]] && bindkey -- "${key[Up]}"         up-line-or-history
[[ -n "${key[Down]}"      ]] && bindkey -- "${key[Down]}"       down-line-or-history
[[ -n "${key[Left]}"      ]] && bindkey -- "${key[Left]}"       backward-char
[[ -n "${key[Right]}"     ]] && bindkey -- "${key[Right]}"      forward-char
[[ -n "${key[PageUp]}"    ]] && bindkey -- "${key[PageUp]}"     beginning-of-buffer-or-history
[[ -n "${key[PageDown]}"  ]] && bindkey -- "${key[PageDown]}"   end-of-buffer-or-history
[[ -n "${key[Shift-Tab]}" ]] && bindkey -- "${key[Shift-Tab]}"  reverse-menu-complete
#[[ -n "${key[CRTLL]}"     ]] && bindkey -- "${key[CRTLL]}"      backward-word
#[[ -n "${key[CRTLR]}"     ]] && bindkey -- "${key[CRTLR]}"      forward-word

bindkey "\e[7~" beginning-of-line
bindkey "\e[8~" end-of-line

# required by syntax hightlighting
zle -N backwards-delete-part

# Improve delete movements
bindkey "^[^H" 	    backwards-delete-part  # urxvt: Alt+BackSpace
bindkey "^H" 	    backward-delete-char  # C-H: Backspace
zle -N kill-path-word-forward
bindkey "^[[3^"     kill-path-word-forward  # urxvt: C-delete
bindkey "^[[3;5~"   kill-path-word-forward  # xterm/VTE (Windows Terminal, WSL): C-delete
bindkey "^[[3"      delete-word  # urxvt: Alt-delete
bindkey '^U'        backward-kill-line
bindkey '^K'        kill-line
# Ctrl -> Ctrl <-
# others
bindkey "^F" 	      forward-word
bindkey "^B" 	      backward-word
# term (ssh)
bindkey "^[[1;5D"   backward-word
bindkey "^[[1;5C"   forward-word
# others urxvt
bindkey "^[Od"	    backward-word
bindkey "^[Oc"	    forward-word

# Ctrl+Shift Left/Right: jump to previous/next "/"
backward-slash() {
  local pos=$(( CURSOR - 1 ))
  while (( pos > 0 )) && [[ $BUFFER[pos] != / ]]; do (( pos-- )); done
  CURSOR=$pos
}
zle -N backward-slash

forward-slash() {
  local pos=$(( CURSOR + 2 ))
  local len=$#BUFFER
  while (( pos <= len )) && [[ $BUFFER[pos] != / ]]; do (( pos++ )); done
  (( pos > len )) && pos=$(( len + 1 ))
  CURSOR=$(( pos - 1 ))
}
zle -N forward-slash

bindkey "^[[1;6D" backward-slash
bindkey "^[[1;6C" forward-slash

# History search 
autoload -U    up-line-or-beginning-search
autoload -U    down-line-or-beginning-search
zle -N         up-line-or-beginning-search
zle -N         down-line-or-beginning-search
bindkey "^p"   up-line-or-beginning-search 
bindkey "^n"   down-line-or-beginning-search 
#bindkey "^[[A"      up-line-or-beginning-search # Up
#bindkey "^[[B"      down-line-or-beginning-search # Down

# Movements for compinit
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'l' vi-forward-char

# Uncomment if no fzf
#bindkey "^r" 	      history-incremental-search-backward

# Kill path word ESC+Del
zle -N kill-path-word
bindkey "^[^[[3~" kill-path-word


# Sudo a command
bindkey "^[s"  	    sudo-command-line 

# Ctrl+S defaults to XON/XOFF flow control (freezes the terminal until
# Ctrl+Q) — free it up so zsh can bind it instead.
[[ -t 0 ]] && stty -ixon

to-history() { print -S $BUFFER ; BUFFER= }
zle -N to-history
bindkey '^s' to-history

copy-buffer-to-clipboard() { print -rn -- "$BUFFER" | xclip -selection clipboard 2>/dev/null }
zle -N copy-buffer-to-clipboard
bindkey '^y' copy-buffer-to-clipboard
bindkey '^E' fm-widget


# Alt+Shift+S: speak the clipboard with qtts; press again to stop. Errors go to ~/.local/state/qtts/qtts.log
speak-clipboard() { (( $+commands[qtts] )) && qtts clip --voice Luna --speed 1.2 --toggle &>/dev/null </dev/null &! }
zle -N speak-clipboard
bindkey '\eS' speak-clipboard

# Alt+Shift+R: dictate with qstt; first press starts recording, second stops and inserts the text at the cursor
[[ -r /mnt/e/prj/RH/qstt/shell/qstt.zsh ]] && source /mnt/e/prj/RH/qstt/shell/qstt.zsh
