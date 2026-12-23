#!/bin/sh
# Compila las figuras de un libro a SVG, en la misma carpeta (fig-NN-MM.typ -> fig-NN-MM.svg):
# figures-a/, figures-b/ y, si existe, side-j/guides/figures/. Sin argumentos genera también el
# dibujo de la portada (cover/generate-drawing.py). Los SVG son salidas. Usa el Typst de Quarto.
# La ejecuta site/publish.py en su copia temporal; no usarla en el repositorio (Dropbox).
# Uso, desde la carpeta del libro:
#   sh ../_common/compile-figures.sh               (todas)
#   sh ../_common/compile-figures.sh fig-02-01 ...  (algunas; fig-b-* van a figures-b; fig-apxc-* a side-j/guides/figures)
set -e
fuentes="$(cd "$(dirname "$0")" && pwd)/fonts"
if [ $# -eq 0 ]; then
  [ -f cover/generate-drawing.py ] && python3 cover/generate-drawing.py
  set -- figures-a/fig-*.typ figures-b/fig-*.typ side-j/guides/figures/fig-*.typ
else
  set -- $(for f in "$@"; do case $f in (fig-b-*) echo "figures-b/$f.typ";; (fig-apxc-*) echo "side-j/guides/figures/$f.typ";; (*) echo "figures-a/$f.typ";; esac; done)
fi
for f in "$@"; do
  [ -e "$f" ] || continue
  carpeta=$(dirname "$f")
  nombre=$(basename "$f" .typ)
  quarto typst compile --root . --font-path "$fuentes" "$f" "$carpeta/$nombre.svg"
  echo "$carpeta/$nombre.svg"
done
