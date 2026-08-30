#!/usr/bin/env bash
# Abre un CSV separado por comas en Excel (locale ES) convirtiendo a ';'
# sobre una copia temporal. El original no se modifica.
set -euo pipefail

info() { printf '\033[1;36mℹ  %s\033[0m\n' "$*"; }
err()  { printf '\033[1;31m✖  %s\033[0m\n' "$*" >&2; }

OUT_DIR="${TMPDIR:-/tmp}/ocsv"

convert() {
  python3 - "$1" "$2" <<'PY'
import csv, io, sys

src, dst = sys.argv[1], sys.argv[2]
raw = open(src, 'rb').read()
try:
    text = raw.decode('utf-8-sig')
except UnicodeDecodeError:
    text = raw.decode('cp1252')

rows = csv.reader(io.StringIO(text, newline=''), delimiter=',')
with open(dst, 'w', encoding='utf-8-sig', newline='') as fh:
    csv.writer(fh, delimiter=';', lineterminator='\r\n').writerows(rows)
PY
}

[[ $# -gt 0 ]] || { err "Uso: ocsv fichero.csv [...]"; exit 1; }

mkdir -p "$OUT_DIR"

for src in "$@"; do
  if [[ ! -f $src || ! -r $src ]]; then
    err "No existe o no es legible: $src"
    exit 1
  fi

  dst="$OUT_DIR/$(basename "$src")"
  convert "$src" "$dst"
  info "Copia con ';' → $dst"
  cmd.exe /c start "" "$(wslpath -w "$dst")"
done
