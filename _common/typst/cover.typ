// Cubierta de la colección, común a todos los libros. Los textos y el dibujo de cada libro están en
// <libro>/_typst/book.typ; este archivo se lee desde <libro>/_typst/common/ (enlace a _common/typst).
#import "../book.typ": titulo-portada, subtitulo-portada, dibujo-portada

// Etiqueta del lado bajo el título; con lado: none (miniatura del sitio) no se pone.
#let etiqueta-lado(lado) = {
  let nombre = (A: "TEORÍA", B: "EJERCICIOS").at(lado, default: none)
  if nombre == none [LADO #lado] else [LADO #lado · #nombre]
}

#let portada(lado: "A") = {
  let azul = rgb("#17354A")
  let naranja = rgb("#D76A35")
  set text(font: "Liberation Sans", fill: azul, size: 12pt)
  set par(justify: false, first-line-indent: 0pt, leading: 0.65em)
  set math.equation(numbering: none)
  set align(left)
  place(top + left, dx: 20mm, dy: 20mm)[
    #text(size: 10pt, tracking: 1pt)[COLECCIÓN DE LIBROS DE INVESTIGACIÓN OPERATIVA]
  ]
  place(top + left, dx: 20mm, dy: 39mm)[
    #rect(width: 16mm, height: 1.3mm, fill: naranja, stroke: none)
  ]
  place(top + left, dx: 19mm, dy: 51mm, block(width: 180mm)[
    #set text(size: 48pt, weight: "bold", tracking: -1.2pt)
    #set par(leading: 0.15em)
    #titulo-portada
  ])
  // "Lado A" es parte del título (<título> — Lado A), no del subtítulo
  if lado != none {
    place(top + left, dx: 20mm, dy: 98mm)[
      #text(size: 16pt, weight: "bold", tracking: 1pt, fill: naranja)[#etiqueta-lado(lado)]
    ]
  }
  place(top + left, dx: 20mm, dy: 112mm, block(width: 170mm)[
    #text(size: 18pt, subtitulo-portada)
  ])
  place(top + left, dx: 20mm, dy: 140mm)[
    #text(size: 15pt, weight: "medium")[Rodrigo Linfati]
  ]
  dibujo-portada
}
