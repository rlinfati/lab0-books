#import "/_typst/common/figure-style.typ": *
#show: figura

// Turnos del centro de llamados con jornada completa y parcial (lado B, cap. 7).
// Solución verificada con HiGHS: 672 M$/día; f1 = f3 = f5 = 4, q2 = q6 = 4.
#let s = 9.5pt
#let gr = gris.darken(25%)
#cetz.canvas({
  import cetz.draw: *
  let ux = 0.62                    // cm por hora
  let X(hora) = (hora - 8) * ux
  let grupos = (
    (8, 16, "completa", [4 completos 08–16]),
    (10, 14, "parcial", [4 parciales 10–14]),
    (12, 20, "completa", [4 completos 12–20]),
    (16, 24, "completa", [4 completos 16–24]),
    (18, 22, "parcial", [4 parciales 18–22]),
  )
  // --- Panel superior: Gantt ---
  let y0 = 3.5                     // base del panel superior
  let alto = 0.5
  for h in range(8, 25, step: 2) {
    line((X(h), y0 - 0.15), (X(h), y0 + 5 * 0.7 + 0.1), stroke: (paint: claro, thickness: 0.5pt))
  }
  for (i, (a, b, tipo, et)) in grupos.enumerate() {
    let y = y0 + (4 - i) * 0.7
    let col = if tipo == "completa" { azul } else { naranja }
    rect((X(a), y), (X(b), y + alto), fill: col.lighten(if tipo == "completa" { 15% } else { 10% }), stroke: none)
    content(((X(a) + X(b)) / 2, y + alto / 2), text(size: 8.5pt, fill: white)[*#et*])
  }
  // leyenda
  rect((X(24) + 0.4, y0 + 2.9), (X(24) + 0.75, y0 + 3.2), fill: azul.lighten(15%), stroke: none)
  content((X(24) + 0.85, y0 + 3.05), text(size: 8.5pt)[jornada completa (8 h)], anchor: "west")
  rect((X(24) + 0.4, y0 + 2.3), (X(24) + 0.75, y0 + 2.6), fill: naranja.lighten(10%), stroke: none)
  content((X(24) + 0.85, y0 + 2.45), text(size: 8.5pt)[jornada parcial (4 h)], anchor: "west")

  // --- Panel inferior: cobertura y requerimiento ---
  let uy = 0.22                    // cm por ejecutivo
  let r = (4, 8, 12, 8, 8, 12, 8, 4)
  line((0, 0), (X(24), 0), stroke: 0.6pt)
  line((0, 0), (0, 13 * uy), stroke: 0.6pt)
  for v in (0, 4, 8, 12) {
    line((-0.08, v * uy), (0, v * uy), stroke: 0.6pt)
    content((-0.15, v * uy), text(size: 9pt)[#v], anchor: "east")
    if v > 0 { line((0, v * uy), (X(24), v * uy), stroke: (paint: claro, thickness: 0.5pt)) }
  }
  for h in range(8, 25, step: 2) {
    line((X(h), 0), (X(h), -0.08), stroke: 0.6pt)
    content((X(h), -0.15), text(size: 9pt)[#if h < 10 [0#h:00] else [#h:00]], anchor: "north")
  }
  // cobertura (barras por bloque)
  for (b, v) in r.enumerate() {
    let h = 8 + 2 * b
    rect((X(h), 0), (X(h + 2), v * uy), fill: verde.lighten(70%), stroke: none)
  }
  // trabajando (escalón) y requerimiento (punteado)
  let pts = ()
  for (b, v) in r.enumerate() {
    let h = 8 + 2 * b
    pts.push((X(h), v * uy)); pts.push((X(h + 2), v * uy))
  }
  line(..pts, stroke: (paint: verde, thickness: 1.6pt))
  line(..pts, stroke: (paint: naranja, thickness: 1.1pt, dash: "dashed"))
  content((-0.85, 6.5 * uy), text(size: 9.5pt)[ejecutivos], angle: 90deg)
  content((X(16), -0.6), text(size: 9.5pt)[hora del día], anchor: "north")
  line((X(24) + 0.4, 10 * uy), (X(24) + 0.75, 10 * uy), stroke: (paint: verde, thickness: 1.6pt))
  content((X(24) + 0.85, 10 * uy), text(size: 8.5pt)[ejecutivos trabajando], anchor: "west")
  line((X(24) + 0.4, 7.5 * uy), (X(24) + 0.75, 7.5 * uy), stroke: (paint: naranja, thickness: 1.1pt, dash: "dashed"))
  content((X(24) + 0.85, 7.5 * uy), text(size: 8.5pt)[requeridos $r_b$], anchor: "west")
  content((X(24) + 0.85, 5 * uy), text(size: 8.5pt, fill: gr)[(coinciden en\ los ocho bloques)], anchor: "west")
})
