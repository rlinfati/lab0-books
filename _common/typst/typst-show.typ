// Partial propio, común a los libros (reemplaza el typst-show.typ de orange-book):
// tamaño carta, 12 pt, portada de la colección y páginas iniciales antes del índice.
#import "_typst/common/orange-book/lib.typ": book, part, chapter, appendices
#import "_typst/common/front-matter.typ": paginas-iniciales
#import "_typst/common/cover.typ": portada
#import "_typst/common/version.typ": frase-version
#import "_typst/book.typ": subtitulo

// Lado que se compila (A o B), desde la variable `lado` del perfil de Quarto.
#let lado = "$if(lado)$$lado$$else$A$endif$"

// Tipos de letra: solo los de _common/fonts (font-paths en _quarto-a.yml y _quarto-b.yml).
// Cuerpo Liberation Serif, código Liberation Mono, matemáticas Libertinus Math; portada y
// contratapa usan Liberation Sans (cover.typ, back-cover.typ). Sin respaldo en otras fuentes.
#set text(font: "$if(mainfont)$$mainfont$$else$Liberation Serif$endif$", fallback: false)
#show math.equation: set text(font: "$if(mathfont)$$mathfont$$else$Libertinus Math$endif$")
#show raw: set text(font: "$if(codefont)$$codefont$$else$Liberation Mono$endif$")
// ✓ no existe en esas fuentes: se dibuja (color y tamaño del texto). Igual en figure-style.typ.
#show "✓": it => context box(width: 0.75em, height: 0.65em, curve(
  stroke: (paint: text.fill, thickness: 0.1em, cap: "round", join: "round"),
  curve.move((0.08em, 0.35em)), curve.line((0.28em, 0.6em)), curve.line((0.68em, 0.02em)),
))

// Sin palabras cortadas con guion al final de línea
#set text(hyphenate: false)

// Título del índice general (Typst lo llamaría solo «Índice»)
#set outline(title: [Índice de contenidos])

#show: book.with(
$if(title)$
  title: [$title$ — Lado #lado],
$endif$
  subtitle: [
    #subtitulo
    #v(0.8cm)
    #text(size: 0.85em)[Colección de Libros de Investigación Operativa]
    #v(0.8cm)
    #text(size: 0.6em)[#frase-version]
  ],
$if(by-author)$
  author: "$for(by-author)$$it.name.literal$$sep$, $endfor$",
$endif$
$if(date)$
  date: "$date$",
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
  paper-size: "$if(papersize)$$papersize$$else$us-letter$endif$",
  font-size: $if(fontsize)$$fontsize$$else$12pt$endif$,
  main-color: brand-color.at("primary", default: blue),
  logo: {
    let logo-info = brand-logo.at("medium", default: none)
    if logo-info != none { image(logo-info.path, alt: logo-info.at("alt", default: none)) }
  },
  cover-page: portada(lado: lado),
  copyright: paginas-iniciales(lado: lado),
$if(toc-depth)$
  outline-depth: $toc-depth$,
$endif$
$if(lof)$
  list-of-figure-title: "Índice de figuras",
$endif$
$if(lot)$
  list-of-table-title: "Índice de tablas",
$endif$
$if(quarto.language.crossref-ch-prefix)$
  supplement-chapter: "$quarto.language.crossref-ch-prefix$",
$endif$
)

// Índices de figuras y de tablas (Quarto usa sus propios tipos de figura,
// que orange-book no reconoce; por eso se generan aquí).
#outline(title: [Índice de figuras], target: figure.where(kind: "quarto-float-fig"))
#outline(title: [Índice de tablas], target: figure.where(kind: "quarto-float-tbl"))
