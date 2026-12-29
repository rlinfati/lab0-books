// Páginas iniciales del libro, antes del índice general.
// orange-book las recibe como `copyright` y las ubica después de la cubierta.

#import "../book.typ": titulo, subtitulo, doi, isbn, materias
#import "@preview/tiaoma:0.4.0": qrcode
#let serie = [Colección de Libros de Investigación Operativa]
#let autor = [Rodrigo Linfati]
#let orcid = "0000-0002-7659-383X"
#let lugar = [Concepción, Chile]
#let anio = [2027]
#let url = "https://rlinfati.github.io/lab0-books"
// Enlace del DOI, o el sitio si el libro aún no tiene DOI
#let doi-url = if doi != none { "https://doi.org/" + doi } else { none }
#import "version.typ": version, es-fecha, frase-version

// Código QR con su leyenda debajo
#let qr(destino, leyenda) = box(width: 2.6cm, align(center)[
  #qrcode(destino, width: 2.2cm)
  #v(-0.3em)
  #text(size: 0.85em, leyenda)
])

// Ficha bibliográfica (catalogación en la publicación). El editor es el autor. Cada libro es un
// título independiente: la página de créditos nombra la colección solo arriba (ni en la cita ni en
// la ficha).
// Las páginas son las físicas del PDF, hasta la contratapa (etiqueta <fin-del-libro>).
#let ficha(lado, nombre, isbn-lado) = block(
  width: 100%, inset: 0.8em, stroke: 0.5pt + luma(120),
)[
  #set par(justify: false, hanging-indent: 1.5em)
  #set text(size: 0.95em)
  Linfati, Rodrigo, autor. \
  #titulo. Lado #lado, #nombre : #subtitulo / Rodrigo
  Linfati. -- #frase-version. -- #lugar : Rodrigo Linfati, #anio. \
  1 recurso en línea (#context {
    let fin = query(<fin-del-libro>)
    if fin.len() > 0 [#fin.first().location().page() páginas] else [PDF]
  }) : ilustraciones. \
  ISBN: #if isbn-lado != none [#isbn-lado] else [pendiente]. #if doi != none [DOI: #doi.] \
  #materias.enumerate().map(((i, m)) => [#(i + 1). #m.]).join([ ]) I. Título.

  #align(right)[CDD 658.4034]
]

#let paginas-iniciales(lado: "A") = {
  let nombre = (A: "Teoría", B: "Ejercicios").at(lado, default: none)
  let isbn-lado = isbn.at(lado, default: none)
  let letra = lado
  let lado = if nombre == none [Lado #lado] else [Lado #lado · #nombre]
  set par(first-line-indent: 0em, justify: true)

  // Portada interior
  place(top + center, dy: 3cm, block(height: 19cm)[
    #set align(center)
    #text(size: 2.2em, weight: "bold", titulo)
    #v(0.2cm)
    #text(size: 1.3em, weight: "bold", lado)
    #v(0.6cm)
    #text(size: 1.4em, subtitulo)
    #v(3cm)
    #text(size: 1.3em, autor)
    #v(1fr)
    #text(size: 1em, serie)
    #v(0.4cm)
    #text(size: 0.9em)[#frase-version]
  ])

  // Página de créditos
  pagebreak()
  set text(size: 0.8em)
  align(bottom)[
    *#titulo — #lado.* #subtitulo \
    #serie

    Copyright © #anio #autor (ORCID #link("https://orcid.org/" + orcid, orcid))

    *Licencia.* Esta obra y todo el material del libro (lados A, B, J y P, incluido el código)
    están bajo la licencia Creative Commons Atribución-NoComercial-CompartirIgual 4.0
    Internacional (CC BY-NC-SA 4.0). Usted puede copiarla, redistribuirla, adaptarla y
    transformarla siempre que reconozca la autoría, indique si hizo cambios, no la use con fines
    comerciales y distribuya su contribución bajo la misma licencia. Texto completo:
    #link("https://creativecommons.org/licenses/by-nc-sa/4.0/deed.es")

    *Sitio web, código y erratas:* #link(url) \
    *DOI:* #if doi != none { link(doi-url, doi) } else [pendiente (se asignará con Zenodo)] \
    *ISBN:* #if isbn-lado != none [#isbn-lado] else [pendiente, a la espera de la primera edición]

    *Cómo citar:* Linfati, R. (#anio). #emph[#titulo — #lado. #subtitulo]. #if doi != none { link(doi-url) } else { url }

    *Versión:* #if es-fecha [compilada el #version.] else [#version.] Compare con la versión que
    indica el sitio web para saber si tiene la última.

    Empresas Collao, sus divisiones, Los Lirios, Nonguén y todos los datos de los ejemplos son
    ficticios. Cualquier parecido con empresas reales es coincidencia.

    Los modelos, datos y código se entregan "tal cual", con fines educativos y sin garantía de
    ningún tipo. El autor no se responsabiliza por decisiones tomadas a partir de ellos.

    Ilustración de portada vectorial en SVG; composición en Typst. \
    Compuesto con Quarto y Typst.

    #align(center)[
      #if doi != none { qr(doi-url)[DOI del libro] }
      #h(1cm)
      #qr(url)[Sitio web]
    ]

    #ficha(letra, nombre, isbn-lado)
  ]
  pagebreak()
}
