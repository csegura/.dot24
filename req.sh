#!/bin/bash

# check if a package is installed if not install it
# Usage: check_package <package_name_x86> <package_name_arm>
function check_package () {
  local PKG=$1
  if [[ $ARCH = "arm" && ! -z $2 ]]; then
      PKG=$2
  fi
  echo "Check $PKG ..."
  if ! dpkg -l "$PKG" 2>/dev/null | grep -q "^ii"; then
      echo "Package $PKG is not installed"
      echo "Installing $PKG ($ARCH)"
      sudo apt-get install "$PKG"
  else
      echo "Already installed $PKG ($ARCH)"
  fi
}

function set_arch () {
  ARCH=$(uname -m)
  case $ARCH in
    armv5*) ARCH="arm";;
    armv6*) ARCH="arm";;
    armv7*) ARCH="arm";;
    aarch64) ARCH="arm64";;
    x86) ARCH="386";;
    x86_64) ARCH="amd64";;
    i686) ARCH="386";;
    i386) ARCH="386";;
  esac
}
# Installs the latest release of github.com/csegura/<name> as a .deb, or
# upgrades it when a newer release exists. Usage: install_release_deb qfm
function install_release_deb () {
  local name=$1 repo latest current dir deb
  repo=https://github.com/csegura/$name
  echo "Check $name ..."
  if [[ $ARCH != "amd64" && $ARCH != "arm64" ]]; then
    echo "ERROR: $name has no package for $ARCH. Build it from source (make install)."
    return 1
  fi
  # /releases/latest redirects to /releases/tag/vX.Y.Z
  latest=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$repo/releases/latest")
  latest=${latest##*/}
  [[ $latest == v* ]] ||
    { echo "ERROR: $name not installed (cannot find the latest release)"; return 1; }
  current=$(dpkg-query -W -f='${Version}' "$name" 2>/dev/null)
  if [[ "v$current" == "$latest" ]]; then
    echo "Already installed $name $current"
    return 0
  fi
  echo "Installing $name $latest ($ARCH)"
  dir=$(mktemp -d) || return 1
  chmod 755 "$dir"   # apt reads the package as another user
  deb=${name}_${latest#v}_${ARCH}.deb
  curl -fsSL --output-dir "$dir" -O "$repo/releases/download/$latest/$deb" \
      -O "$repo/releases/download/$latest/$deb.sha256" &&
    (cd "$dir" && sha256sum -c "$deb.sha256") &&
    sudo apt-get install "$dir/$deb"
  local status=$?
  rm -rf "$dir"
  [[ $status -eq 0 ]] || echo "ERROR: $name not installed"
  return $status
}

# Builds and installs a private Rust tool from github.com/csegura/<repo> with
# its `make install`. These repos have no releases, so it needs cargo and a gh
# login, and it asks first. Usage: install_private_rust qtts_r qtts [apt-deps...]
function install_private_rust () {
  local repo=$1 bin=$2 dir answer status
  shift 2
  echo "Check $bin ($repo, private) ..."
  if [[ ! -t 0 ]]; then
    echo "Skipping $bin: not an interactive terminal, nothing to ask."
    return 0
  fi
  if command -v "$bin" &>/dev/null; then
    read -r -p "$bin is installed. Rebuild and reinstall it from $repo? [y/N] " answer
  else
    read -r -p "Build and install $bin from the private repo $repo? [y/N] " answer
  fi
  [[ $answer == [yY]* ]] || { echo "Skipped $bin."; return 0; }
  command -v cargo &>/dev/null ||
    { echo "ERROR: $bin not installed (cargo is missing; install Rust from https://rustup.rs)"; return 1; }
  command -v gh &>/dev/null && gh auth status &>/dev/null ||
    { echo "ERROR: $bin not installed (run: gh auth login)"; return 1; }
  local dep
  for dep in "$@"; do check_package "$dep"; done
  dir=$(mktemp -d) || return 1
  # HTTPS with the gh login: the SSH key is not always accepted by GitHub
  git -c credential.helper= -c credential.helper='!gh auth git-credential' \
      clone --depth 1 "https://github.com/csegura/$repo.git" "$dir/$repo" &&
    make -C "$dir/$repo" install
  status=$?
  rm -rf "$dir"
  [[ $status -eq 0 ]] || echo "ERROR: $bin not installed"
  return $status
}

set_arch
echo $(uname -m)
echo $ARCH

mkdir -p ~/.cache/zsh
mkdir -p ~/.cache/vim

# fzf.vim plugin (native vim pack)
mkdir -p ~/.vim/pack/plugins/start
if [ ! -d ~/.vim/pack/plugins/start/fzf.vim ]; then
  git clone https://github.com/junegunn/fzf.vim ~/.vim/pack/plugins/start/fzf.vim
fi

# Check and install
check_package zsh                       # zsh shell
check_package zsh-autosuggestions       # zsh autosuggestions
check_package zsh-syntax-highlighting   # zsh syntax-highlighting command line
check_package fd-find                   # better find (use with fuzzy find)
# fzf from git (apt version is too old for fzf.vim)
if [ ! -d ~/.fzf ]; then
  git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
fi
if [ ! -f ~/.fzf/bin/fzf ]; then
  ~/.fzf/install --bin
fi
check_package vim                       # vim
check_package bat                       # better cat (used with fzf) - binary installed as batcat
check_package wget
# zoxide - z jumper
if ! command -v zoxide &>/dev/null; then
  if apt-cache show zoxide &>/dev/null 2>&1; then
    check_package zoxide
  else
    echo "zoxide not in apt repos, installing via curl..."
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
  fi
else
  echo "Already installed zoxide ($ARCH)"
fi
check_package git                       # git
check_package tmux                      # terminal multiplexer
check_package curl                      # for install rgrc
check_package jq                        # json-processor
check_package unzip                     # for unziping files
check_package rgrc                      # rusty generic colouriser
check_package btop                      # better top (htop alternative)

check_package ripgrep                   # better grep
check_package sd                        # better sed
install_release_deb qfm || QFM_FAILED=1   # file manager (fm, Ctrl+E)
install_release_deb qv || QV_FAILED=1      # terminal viewer
# Private Rust tools, built from source after asking (no releases yet)
install_private_rust qtts_r qtts libespeak-ng1 espeak-ng-data pulseaudio-utils wl-clipboard || QTTS_FAILED=1
install_private_rust qstt_r qstt pulseaudio-utils wl-clipboard ffmpeg || QSTT_FAILED=1


# install rgrc (https://github.com/lazywalker/rgrc)
# NOTE: curl-pipe-sh pattern — review script before running
curl -sS https://raw.githubusercontent.com/lazywalker/rgrc/master/script/install.sh | sudo sh -s -- --yes

# symlink batcat -> bat for convenience
if [ -f /usr/bin/batcat ] && [ ! -f /usr/bin/bat ]; then
  sudo ln -s /usr/bin/batcat /usr/bin/bat
fi

# Link config files
ln -s -f ~/.dotfiles/zsh/.zshrc ~/.zshrc
ln -s -f ~/.dotfiles/vim/vimrc ~/.vimrc
ln -s -f ~/.dotfiles/zsh/.zprofile ~/.zprofile
ln -s -f ~/.dotfiles/tmux/tmux.conf ~/.tmux.conf

ln -s -f ~/.dotfiles/.Xdefaults ~/.Xdefaults
ln -s -f ~/.dotfiles/git/.gitconfig ~/.gitconfig

# backup config — create ~/.config/backup/backup.conf if not present
mkdir -p ~/.config/backup
if [ ! -f ~/.config/backup/backup.conf ]; then
  cp ~/.dotfiles/misc/backup/backup.conf.example ~/.config/backup/backup.conf
  echo "Created ~/.config/backup/backup.conf — edit SOURCES and SSH_KEY for this machine"
else
  echo "Already exists ~/.config/backup/backup.conf"
fi

# change shell
sudo chsh --shell /bin/zsh $(whoami)

# Repeated at the end, where it is not lost in the output above
if [[ -n "${QFM_FAILED:-}" ]]; then
  echo "WARNING: qfm is NOT installed; fm falls back to fm_fzf. Run req.sh again."
fi
if [[ -n "${QV_FAILED:-}" ]]; then
  echo "WARNING: qv is NOT installed. Run req.sh again."
fi
if [[ -n "${QTTS_FAILED:-}" ]]; then
  echo "WARNING: qtts (qtts_r) is NOT installed. Run req.sh again."
fi
if [[ -n "${QSTT_FAILED:-}" ]]; then
  echo "WARNING: qstt (qstt_r) is NOT installed. Run req.sh again."
fi
