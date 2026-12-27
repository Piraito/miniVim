#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
bash ./minivim --check
dest="$HOME/.local/share/minivim"
bin="$HOME/.local/bin/minivim"
if [[ ${1:-} == --actualizar ]]; then
  if [[ ! -L "$bin" || "$(readlink -- "$bin")" != "$dest/minivim" || -L "$dest" ]]; then
    echo 'No se reconoce la instalación de miniVim para este usuario.' >&2
    exit 1
  fi
  # Revisar los tres archivos antes de actualizar la copia instalada.
  declare -A original=(
    [minivim]=997d9b3d17bf48cf7dadad452312873496ac3ed9
    [mini.vim]=0c2527f2aca6b9cb0c7d821c0b1d7eedc3a57c5a
    [README.md]=4d37b4547c5faf5e6370e8e020eb67d496e2c9a5
  )
  for file in minivim mini.vim README.md; do
    target="$dest/$file"
    if [[ -L "$target" || ! -f "$target" ]] ||
       { ! cmp -s -- "$file" "$target" && [[ "$(git hash-object --no-filters "$target")" != "${original[$file]}" ]]; }; then
      echo "Se conserva la instalación. Archivo modificado o desconocido: $target" >&2
      exit 1
    fi
  done
  install -m 755 minivim "$dest/"
  install -m 644 mini.vim README.md "$dest/"
  echo 'miniVim actualizado en ~/.local/bin/minivim'
  exit 0
fi
if [[ -e "$bin" || -L "$bin" || -e "$dest" || -L "$dest" ]]; then
  echo 'Ya existe el lanzador o el directorio de miniVim. No se ha sobrescrito nada.' >&2
  exit 1
fi
mkdir -p -- "$HOME/.local/bin" "$HOME/.local/share"
mkdir -- "$dest"
install -m 755 minivim "$dest/"
install -m 644 mini.vim README.md "$dest/"
ln -sT -- "$dest/minivim" "$bin"
echo 'Instalado en ~/.local/bin/minivim. Abre un proyecto con ~/.local/bin/minivim .'
