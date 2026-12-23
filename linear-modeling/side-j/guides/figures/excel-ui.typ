// Elementos de interfaz para los esquemas del Solver de Excel (guía «Solver de Excel» del lado J).
// Son dibujos hechos con código, no capturas: imitan la disposición de Excel en español, sin
// logotipos. Se importan desde fig-apxc-*.typ, que se compilan con ../_common/compile-figures.sh.
#import "/_typst/common/figure-style.typ": azul, naranja, gris, claro, verde

#let borde = rgb("#B7BEC5")
#let fondo-ventana = rgb("#F3F4F6")
#let fondo-hoja = white
#let encabezado = rgb("#E6E9EC")
#let resalte = rgb("#FFF2CC")      // celdas de variables
#let seleccion = rgb("#2F6FB3")     // selección y botón principal

// Página de los esquemas: Liberation Sans, como una interfaz
#let esquema(cuerpo) = {
  set page(width: auto, height: auto, margin: 6pt, fill: white)
  set text(font: "Liberation Sans", size: 9pt, lang: "es", fallback: false)
  cuerpo
}

// Ventana con barra de título
#let ventana(titulo, ancho: 11cm, cuerpo) = block(
  width: ancho, stroke: 0.8pt + borde, radius: 4pt, clip: true, fill: fondo-ventana,
  {
    block(width: 100%, fill: white, inset: (x: 8pt, y: 5pt), below: 0pt,
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
        text(weight: "bold", titulo),
        text(fill: gris, size: 10pt, sym.times)))
    line(length: 100%, stroke: 0.5pt + borde)
    block(width: 100%, inset: 9pt, above: 0pt, cuerpo)
  },
)

// Botón; principal = relleno azul
#let boton(rotulo, principal: false, ancho: auto) = box(
  width: ancho, inset: (x: 9pt, y: 4pt), radius: 3pt,
  stroke: 0.6pt + (if principal { seleccion } else { borde }),
  fill: if principal { seleccion } else { white },
  align(center, text(fill: if principal { white } else { black }, rotulo)),
)

// Casilla de verificación, marcada o no (la marca se dibuja: no depende de la fuente)
#let casilla(marcada, rotulo) = box(baseline: 1.5pt, {
  box(width: 8.5pt, height: 8.5pt, stroke: 0.6pt + (if marcada { seleccion } else { gris }),
    radius: 1.5pt, fill: if marcada { seleccion } else { white },
    if marcada {
      place(curve(stroke: (paint: white, thickness: 1.2pt, cap: "round", join: "round"),
        curve.move((1.8pt, 4.4pt)), curve.line((3.6pt, 6.3pt)), curve.line((6.9pt, 2.2pt))))
    })
  h(4pt)
  rotulo
})

// Botón de opción (radio)
#let opcion(marcada, rotulo) = box(baseline: 1.5pt, {
  box(width: 8.5pt, height: 8.5pt, radius: 50%, stroke: 0.6pt + (if marcada { seleccion } else { gris }),
    fill: white,
    if marcada { place(dx: 2.25pt, dy: 2.25pt, circle(radius: 2pt, fill: seleccion)) })
  h(4pt)
  rotulo
})

// Campo de texto
#let campo(contenido, ancho: 100%) = box(
  width: ancho, inset: (x: 5pt, y: 3.5pt), stroke: 0.6pt + borde, fill: white,
  text(font: "Liberation Mono", size: 8.5pt, contenido),
)

// Lista desplegable
#let desplegable(contenido, ancho: 100%) = box(
  width: ancho, inset: (x: 5pt, y: 3.5pt), stroke: 0.6pt + borde, fill: white,
  grid(columns: (1fr, auto), contenido,
    polygon(fill: black, (0pt, 0pt), (6pt, 0pt), (3pt, 3.5pt))),
)

// Hoja de cálculo: celdas[fila] = lista de valores; un valor (span: n, body: x) ocupa n columnas
// (como el texto de Excel que sigue sobre las celdas vacías de al lado). Encabezados A, B, ... y
// números de fila. formato(fila, col) -> diccionario opcional con fill, bold, align, mono.
#let hoja(anchos, celdas, primera-fila: 1, formato: (f, c) => (:)) = {
  let letras = "ABCDEFGHIJ".clusters()
  let n = anchos.len()
  let cuerpo = ()
  for (i, fila) in celdas.enumerate() {
    cuerpo.push(table.cell(fill: encabezado, align: center + horizon, text(fill: gris, str(primera-fila + i))))
    let j = 0
    for valor in fila {
      let span = 1
      if type(valor) == dictionary { span = valor.span; valor = valor.body }
      let fmt = formato(i, j)
      let t = if fmt.at("mono", default: false) { text(font: "Liberation Mono", size: 8pt, valor) } else { valor }
      if fmt.at("bold", default: false) { t = strong(t) }
      cuerpo.push(table.cell(colspan: span,
        fill: fmt.at("fill", default: fondo-hoja),
        align: fmt.at("align", default: left + horizon),
        box(t)))
      j += span
    }
  }
  table(
    columns: (18pt, ..anchos),
    stroke: 0.4pt + borde,
    inset: (x: 4pt, y: 3.2pt),
    table.header(table.cell(fill: encabezado)[], ..range(n).map(i => table.cell(fill: encabezado, align: center, text(fill: gris, letras.at(i))))),
    ..cuerpo,
  )
}
