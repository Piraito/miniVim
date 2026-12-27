#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
bash ./minivim --check
dest="$HOME/.local/share/minivim"
bin="$HOME/.local/bin/minivim"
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
