Plantilla orange-book para Typst, copiada (vendorizada) y modificada para esta serie.

Origen: paquete Typst "orange-book" 0.7.1, de Flavio Barisi
  Descarga oficial: https://packages.typst.org/preview/orange-book-0.7.1.tar.gz
  (esta copia se tomó de la versión 0.7.1 que trae Quarto, igual a la oficial)
  https://typst.app/universe/package/orange-book
  https://github.com/flavio20002/typst-orange-template
Inspirado en la plantilla LaTeX "The Legrand Orange Book". Licencia MIT No Attribution (LICENSE).
Quarto la trae incluida como formato de libro Typst:
  /Applications/quarto/share/extension-subtrees/orange-book/

Cambios respecto del original (lib.typ):
- capítulos y partes empiezan en la página siguiente (no en página impar): sin páginas en blanco.
- portadas sin número; desde el índice, números romanos (i, ii, ...); el capítulo 1 reinicia en 1 (bloque Typst al inicio del capítulo 1).
- el encabezado muestra el número de página con su formato (romano o arábigo).
