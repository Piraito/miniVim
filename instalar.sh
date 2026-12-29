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
  # Las instalaciones anteriores a la publicación no incluyen LICENSE.
  if [[ -L "$dest/LICENSE" ]] || { [[ -e "$dest/LICENSE" ]] &&
     { [[ ! -f "$dest/LICENSE" ]] || ! cmp -s -- LICENSE "$dest/LICENSE"; }; }; then
    echo "Se conserva la instalación. Archivo modificado o desconocido: $dest/LICENSE" >&2
    exit 1
  fi
  declare -A original=(
    [minivim]=997d9b3d17bf48cf7dadad452312873496ac3ed9
    [mini.vim]=0c2527f2aca6b9cb0c7d821c0b1d7eedc3a57c5a
    [README.md]=4d37b4547c5faf5e6370e8e020eb67d496e2c9a5
  )
  declare -A v02=(
    [minivim]=5d361ff96cc5134b24c19c8397c98f2e975184c3
    [mini.vim]=214d2bcb2103c9a953197e439c49aac4b521d1e9
    [README.md]=183485ab59c34ad8bab693b68f02cff58f38cc31
  )
  declare -A v03=(
    [minivim]=b8465ef3e42a4935aa0633d5eae822b03c64d19d
    [mini.vim]=9b223b4919b281f0cc51c203326d764016ecdb6a
    [README.md]=205f4afd90716fb67cc4e5ef0d440355f8fc5ffe
  )
  declare -A v04=(
    [minivim]=695f8bf77a6387ab1d15a5d7261470ac33883a3c
    [mini.vim]=f934876fb07d2f9cf79afb45be7164850f8a2f1f
    [README.md]=08f71486ec0c4cc78dc7f9bc178491ef154b5485
  )
  declare -A v050=(
    [minivim]=9989afdd9489c2698849ddd4592c924c9c6c0645
    [mini.vim]=b2fa97609b2d4b89d33eef6da9aa37e30d7bc346
    [README.md]=ca3afdc6b13d62455ce39c2cda24f860a6bc8ed6
  )
  declare -A v051=(
    [minivim]=1451c21c9357443a10539131a004d8718b86d1c0
    [mini.vim]=ed233d0a3e20ef33d9e081f148c1b7c84afa136a
    [README.md]=df579059369f0f1189461f7f6fd5d8f27c031fe1
  )
  declare -A v060=(
    [minivim]=8828c01f25dfc7cff2109eb34bd0e9512d1c992a
    [mini.vim]=492103970fd69a661cd89ae653d1a65bedec04fa
    [README.md]=52d7bdaaa28b65eeebd7f39fef13e6916456b8f1
  )
  declare -A v061=(
    [minivim]=2da4587efb1c313e2cd74d25df18b70c2e83a19c
    [mini.vim]=398fc0211b3cc7c922ee49fff3fa2943c4fe14c0
    [README.md]=d79b1f4679497a5a5310786607ee963e018a3ef9
  )
  declare -A v062=(
    [minivim]=9dcac93f3f1ac6719366e08cc450626a292fe2a0
    [mini.vim]=b49f946c6111c8df1ae1333b6305803d28e22a36
    [README.md]=d9fd5c158ca775c5cd8c8625939f09b0a707a3e0
  )
  declare -A v070=(
    [minivim]=8ee2c211ca1645b7389a0946b153c9bfc120a406
    [mini.vim]=76dcd12dddf50ddf7c0d5e052ad42ffdea66b6c4
    [README.md]=7a6b708070508c3ea9dcad31dc25a2f1fd6c0e09
  )
  declare -A v071=(
    [minivim]=a09f47bf0c6beea0a2348dfcb053b90a4af797c5
    [mini.vim]=767a7a2b04cba7ea4b4cdd0b68830b6331e9989f
    [README.md]=014b181ded0ba0e984d0cc974598eb3863349301
  )
  declare -A v072=(
    [minivim]=f4b2bf55e77e8cc633311de544927829111c0522
    [mini.vim]=7588ac167c90279c6933bd1c3992b57ef880df0e
    [README.md]=894625a2c07bfef7f01a76e050c975dc98c3b07a
  )
  known_copy() {
    local file=$1 target=$2 hash
    [[ -f "$target" && ! -L "$target" ]] || return 1
    cmp -s -- "$file" "$target" && return 0
    hash=$(git hash-object --no-filters "$target") || return 1
    [[ "$hash" == "${original[$file]}" || "$hash" == "${v02[$file]}" ||
       "$hash" == "${v03[$file]}" || "$hash" == "${v04[$file]}" ||
       "$hash" == "${v050[$file]}" || "$hash" == "${v051[$file]}" ||
       "$hash" == "${v060[$file]}" || "$hash" == "${v061[$file]}" ||
       "$hash" == "${v062[$file]}" || "$hash" == "${v070[$file]}" ||
       "$hash" == "${v071[$file]}" || "$hash" == "${v072[$file]}" ||
       ( "$file" == README.md && "$hash" == 40cdfa3e1258f4bf7024046bece49fb426aa77aa ) ]]
  }
  for file in minivim mini.vim README.md; do
    target="$dest/$file"
    if ! known_copy "$file" "$target"; then
      echo "Se conserva la instalación. Archivo modificado o desconocido: $target" >&2
      exit 1
    fi
  done
  install -m 755 minivim "$dest/"
  install -m 644 mini.vim README.md LICENSE "$dest/"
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
install -m 644 mini.vim README.md LICENSE "$dest/"
ln -sT -- "$dest/minivim" "$bin"
echo 'Instalado en ~/.local/bin/minivim. Abre un proyecto con ~/.local/bin/minivim .'
