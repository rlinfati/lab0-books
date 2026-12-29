// Contratapa (última página, sin número). Usa la paleta y la fuente de la portada
// (cover.typ): fondo azul de la colección, texto blanco y acento naranja.
//
// Uso (después del último apéndice):
//   #import "_typst/common/back-cover.typ": contratapa
//   #contratapa(lado: lado)
// La contratapa cae siempre en una página física par (reverso), como en un libro impreso; si hace
// falta, se agrega antes una página en blanco con su aviso.
#import "cover.typ": etiqueta-lado
#import "blank-page.typ": salto-a-pagina
#import "../book.typ": titulo, subtitulo, resumen, doi
#import "@preview/tiaoma:0.4.0": qrcode

#let contratapa(lado: "A") = {
  let azul = rgb("#17354A")
  let naranja = rgb("#D76A35")
  let claro = rgb("#C9D6DF")
  salto-a-pagina("even")
  page(
    margin: 0pt,
    fill: azul,
    header: none,
    footer: none,
    numbering: none,
    background: none,
    foreground: none,
  )[
    // Fin del libro: la ficha bibliográfica (front-matter.typ) cuenta las páginas hasta aquí
    #metadata(none) <fin-del-libro>
    #set text(font: "Liberation Sans", fill: white, size: 12pt, hyphenate: false)
    #set par(justify: true, first-line-indent: 0pt, leading: 0.7em)
    #set align(left)

    #place(top + left, dx: 20mm, dy: 20mm)[
      #text(size: 10pt, tracking: 1pt, fill: claro)[COLECCIÓN DE LIBROS DE INVESTIGACIÓN OPERATIVA]
    ]
    #place(top + left, dx: 20mm, dy: 39mm)[
      #rect(width: 16mm, height: 1.3mm, fill: naranja, stroke: none)
    ]
    #place(top + left, dx: 19mm, dy: 50mm, block(width: 170mm)[
      #set par(leading: 0.2em)
      #text(size: 30pt, weight: "bold", tracking: -0.6pt)[#titulo]
      #v(2mm)
      #text(size: 12pt, weight: "bold", tracking: 1pt, fill: naranja)[#etiqueta-lado(lado)]
      #v(4mm)
      #text(size: 15pt, subtitulo)
    ])

    #place(top + left, dx: 20mm, dy: 108mm, block(width: 160mm)[
      #set text(size: 12pt)
      #resumen
    ])

    // Ancho 140 mm: a la derecha va el código QR
    #place(top + left, dx: 20mm, dy: 188mm, block(width: 140mm)[
      #text(size: 10pt, weight: "bold", tracking: 1pt, fill: claro)[LOS CUATRO LADOS DE CADA LIBRO]
      #v(3mm)
      #set text(size: 11pt)
      #grid(
        columns: (14mm, 1fr),
        row-gutter: 2.5mm,
        text(weight: "bold", fill: naranja)[A], [Teoría: conceptos y ejemplos desarrollados paso a paso.],
        text(weight: "bold", fill: naranja)[B], [Ejercicios: desarrollados, resueltos y propuestos.],
        text(weight: "bold", fill: naranja)[J], [Notebooks: modelos en Julia/JuMP y Python/Pyomo, listos para ejecutar.],
        text(weight: "bold", fill: naranja)[P], [Presentaciones: slides para clases, una presentación por capítulo.],
      )
    ])

    // Código QR al DOI del libro (o al sitio, si aún no tiene DOI): oscuro sobre blanco, que es
    // lo que leen todas las cámaras
    #place(bottom + right, dx: -20mm, dy: -42mm, block[
      #set align(center)
      #box(fill: white, inset: 2mm, qrcode(
        if doi != none { "https://doi.org/" + doi } else { "https://rlinfati.github.io/lab0-books" },
        width: 22mm, fill: azul,
      ))
      #v(-1mm)
      #text(size: 9pt, fill: claro)[#if doi != none [DOI del libro] else [Sitio web]]
    ])

    #place(bottom + left, dx: 20mm, dy: -20mm, block(width: 170mm)[
      #rect(width: 100%, height: 0.4pt, fill: claro, stroke: none)
      #v(3mm)
      #set text(size: 10pt, fill: claro)
      #grid(
        columns: (1fr, auto),
        align: (left + bottom, right + bottom),
        [
          #link("https://rlinfati.github.io/lab0-books", text(fill: white, weight: "medium")[rlinfati.github.io/lab0-books]) \
          Rodrigo Linfati
        ],
        [
          © 2027 Rodrigo Linfati \
          Licencia CC BY-NC-SA 4.0
        ],
      )
    ])
  ]
}
