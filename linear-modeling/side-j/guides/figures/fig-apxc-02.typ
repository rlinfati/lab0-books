// fig-apxc-02: la hoja del ejemplo de escritorios y estantes, en vista de fórmulas y de valores.
// Esquema dibujado con código (no es una captura). Separador de argumentos «;», como en Excel
// con coma decimal (Chile y Colombia).
#import "excel-ui.typ": *
#show: esquema

#let anchos-f = (70pt, 54pt, 44pt, 168pt, 14pt, 52pt, 84pt)
#let anchos-v = (70pt, 54pt, 44pt, 40pt, 14pt, 52pt, 84pt)

#let filas(formulas) = {
  let uso(f) = if formulas { "=SUMAPRODUCTO(B" + f + ":C" + f + ";$B$8:$C$8)" } else { (("4"): "40", ("5"): "50", ("6"): "70").at(f) }
  (
    ((span: 7, body: [Escritorios y estantes · Collao Maderas]),),
    ([], [], [], [], [], [], []),
    ([], [Escritorios], [Estantes], [Uso], [], [Disponible], [Unidad]),
    ([Corte], [2], [1], uso("4"), [≤], [40], [h/semana]),
    ([Armado], [1], [2], uso("5"), [≤], [50], [h/semana]),
    ([Tableros], [3], [2], uso("6"), [≤], [80], [tableros/semana]),
    ([Utilidad], [40], [30], [], [], [], [M\$/mueble]),
    ([Muebles], if formulas { [0] } else { [10] }, if formulas { [0] } else { [20] }, [], [], [], [muebles/semana]),
    ([], [], [], [], [], [], []),
    if formulas { ([Utilidad total], (span: 5, body: "=SUMAPRODUCTO(B7:C7;B8:C8)"), [M\$/semana]) } else { ([Utilidad total], [1.000], [], [], [], [], [M\$/semana]) },
  )
}

#let formato(formulas) = (f, c) => {
  let d = (:)
  if f == 0 or f == 2 or (c == 0 and f >= 3) { d.insert("bold", true) }
  if f == 7 and (c == 1 or c == 2) { d.insert("fill", resalte) }
  if f == 9 and c == 1 { d.insert("fill", naranja.lighten(80%)) }
  if (c in (1, 2, 5) and f in (3, 4, 5, 6, 7)) or (c == 3 and f in (3, 4, 5) and not formulas) or (f == 9 and c == 1 and not formulas) {
    d.insert("align", right + horizon)
  }
  if c == 4 { d.insert("align", center + horizon) }
  if formulas and ((c == 3 and f in (3, 4, 5)) or (f == 9 and c == 1)) { d.insert("mono", true) }
  d
}

#let rotulo(t) = block(below: 4pt, text(weight: "bold", fill: azul, t))

#rotulo[Vista de fórmulas (Fórmulas → Mostrar fórmulas)]
#hoja(anchos-f, filas(true), formato: formato(true))
#v(8pt)
#rotulo[Vista de valores, con la solución (10, 20) escrita en las celdas de variables]
#hoja(anchos-v, filas(false), formato: formato(false))
#v(6pt)
#grid(columns: 3, column-gutter: 14pt,
  [#box(width: 10pt, height: 8pt, fill: resalte, stroke: 0.4pt + borde) Celdas de variables],
  [#box(width: 10pt, height: 8pt, fill: naranja.lighten(80%), stroke: 0.4pt + borde) Celda objetivo],
  text(fill: gris)[Datos con su unidad en la columna G])
