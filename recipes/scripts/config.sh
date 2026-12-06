#!/usr/bin/env bash
#DOC: Link the configs saved in misc/.config to ~/.config
set -euo pipefail

src="$HOME/.dotfiles/misc/.config"
dst_root="$HOME/.config"
mkdir -p "$dst_root"

# Keep an existing real file or directory as .orig; refuse to overwrite an old .orig
for path in "$src"/*; do
  name="$(basename "$path")"
  dst="$dst_root/$name"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    [[ -e "$dst.orig" ]] && { echo "error: $dst.orig already exists" >&2; exit 1; }
    mv "$dst" "$dst.orig"
  fi
  ln -sfn "$path" "$dst"
  echo "linked $name"
done
