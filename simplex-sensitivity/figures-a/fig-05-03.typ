// fig-05-03: el cubo de Klee-Minty con tres variables y el recorrido del simplex por sus ocho vértices (cap. 5)
//   max 4 x1 + 2 x2 + x3;  x1 <= 5;  4 x1 + x2 <= 25;  8 x1 + 4 x2 + x3 <= 125;  x >= 0
#import "../_typst/common/figure-style.typ": *
#show: figura

// Escalas por eje (cm por unidad): los rangos son muy distintos (5, 25 y 125)
#let e1 = 0.75
#let e2 = 0.17
#let e3 = 0.05
// Proyección oblicua, como fig-01-04: x1 a la derecha, x2 hacia el fondo, x3 hacia arriba
#let Q(p) = {
  let (a, b, c) = (p.at(0) * e1, p.at(1) * e2, p.at(2) * e3)
  (a + 0.62 * b, c + 0.48 * b)
}

// Los ocho vértices: abajo (x3 = 0) y arriba (sobre 8 x1 + 4 x2 + x3 = 125)
#let A0 = (0, 0, 0)
#let A1 = (5, 0, 0)
#let A2 = (5, 5, 0)
#let A3 = (0, 25, 0)
#let B3 = (0, 25, 25)
#let B2 = (5, 5, 65)
#let B1 = (5, 0, 85)
#let B0 = (0, 0, 125)

#cetz.canvas({
  import cetz.draw: *
  let borde = 1pt + azul
  let oculto = (paint: gris, thickness: 0.8pt, dash: "dashed")
  // ejes, aparte
  let o = (-3.4, 1.6)
  let flecha(d, et, anc) = {
    let f = (o.at(0) + d.at(0), o.at(1) + d.at(1))
    line(o, f, stroke: 0.7pt, mark: (end: "stealth", fill: black))
    content(f, et, anchor: anc, padding: 0.06)
  }
  flecha((1, 0), [$x_1$], "west")
  flecha((0.62, 0.48), [$x_2$], "south-west")
  flecha((0, 1), [$x_3$], "south")
  // cara de arriba (la restricción 8 x1 + 4 x2 + x3 <= 125), suave
  line(Q(B0), Q(B1), Q(B2), Q(B3), close: true, fill: region, stroke: none)
  // aristas ocultas: las del vértice (0, 25, 0)
  line(Q(A3), Q(A0), stroke: oculto)
  line(Q(A3), Q(A2), stroke: oculto)
  line(Q(A3), Q(B3), stroke: oculto)
  // aristas visibles
  for (a, b) in (
    (A0, A1), (A1, A2), (A0, B0), (A1, B1), (A2, B2),
    (B0, B1), (B1, B2), (B2, B3), (B3, B0),
  ) { line(Q(a), Q(b), stroke: borde) }
  // recorrido del simplex: siete iteraciones
  let ruta = (A0, A1, A2, A3, B3, B2, B1, B0)
  for i in range(7) {
    let (p, q) = (Q(ruta.at(i)), Q(ruta.at(i + 1)))
    // se acorta un poco el tramo para no tapar los vértices
    let (dx, dy) = (q.at(0) - p.at(0), q.at(1) - p.at(1))
    let l = calc.sqrt(dx * dx + dy * dy)
    let (ux, uy) = (dx / l, dy / l)
    line((p.at(0) + 0.12 * ux, p.at(1) + 0.12 * uy), (q.at(0) - 0.14 * ux, q.at(1) - 0.14 * uy),
      stroke: 1.6pt + naranja, mark: (end: "stealth", fill: naranja, scale: 1.1))
  }
  // vértices y rótulos (punto y valor de z)
  let rot(p, cuerpo, anc, pad: 0.12) = content(Q(p), text(9pt, cuerpo), anchor: anc, padding: pad)
  for p in (A0, A1, A2, A3, B3, B2, B1) { circle(Q(p), radius: 0.07, fill: azul, stroke: none) }
  circle(Q(B0), radius: 0.11, fill: naranja, stroke: none)
  rot(A0, [$(0, 0, 0)$, $z = 0$], "north-east")
  rot(A1, [$(5, 0, 0)$, $z = 20$], "north-west")
  rot(A2, [$(5, 5, 0)$, $z = 30$], "west")
  rot(A3, [$(0, 25, 0)$, $z = 50$], "east")
  rot(B3, [$(0, 25, 25)$, $z = 75$], "east")
  rot(B2, [$(5, 5, 65)$, $z = 95$], "west")
  rot(B1, [$(5, 0, 85)$, $z = 105$], "west")
  rot(B0, text(fill: naranja, weight: "bold")[óptimo $(0, 0, 125)$, $z = 125$], "east")
})
