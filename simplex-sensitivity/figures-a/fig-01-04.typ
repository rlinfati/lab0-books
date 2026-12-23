// fig-01-04: un poliedro de tres variables (cubo deformado) con un vértice, una arista y una cara destacados (cap. 1)
#import "../_typst/common/figure-style.typ": *
#show: figura

// Poliedro: x1, x2, x3 >= 0 y tres planos inclinados (a . x <= b), uno frente a cada plano coordenado.
#let planos = (
  ((1, 0.15, 0.3), 4),     // frente a x1 = 0
  ((0.1, 1, 0.3), 3.2),    // frente a x2 = 0
  ((0.15, 0.12, 1), 3),    // frente a x3 = 0
)
// Vértice: en cada eje i, k_i = 0 activa x_i = 0 y k_i = 1 activa el plano inclinado i (regla de Cramer)
#let det3(m) = (m.at(0).at(0) * (m.at(1).at(1) * m.at(2).at(2) - m.at(1).at(2) * m.at(2).at(1))
  - m.at(0).at(1) * (m.at(1).at(0) * m.at(2).at(2) - m.at(1).at(2) * m.at(2).at(0))
  + m.at(0).at(2) * (m.at(1).at(0) * m.at(2).at(1) - m.at(1).at(1) * m.at(2).at(0)))
#let V(k1, k2, k3) = {
  let ks = (k1, k2, k3)
  let filas = range(3).map(i => if ks.at(i) == 1 { planos.at(i).at(0) } else { range(3).map(j => if j == i { 1 } else { 0 }) })
  let rhs = range(3).map(i => if ks.at(i) == 1 { planos.at(i).at(1) } else { 0 })
  let d = det3(filas)
  range(3).map(c => det3(range(3).map(i => range(3).map(j => if j == c { rhs.at(i) } else { filas.at(i).at(j) }))) / d)
}
// Proyección oblicua: x1 a la derecha, x2 hacia el fondo, x3 hacia arriba (cm)
#let s = 1.0
#let Q(p) = (s * (p.at(0) + 0.62 * p.at(1)), s * (p.at(2) + 0.48 * p.at(1)))
#let W(k1, k2, k3) = Q(V(k1, k2, k3))

#cetz.canvas({
  import cetz.draw: *
  let borde = 1pt + azul
  let oculto = (paint: gris, thickness: 0.8pt, dash: "dashed")
  // ejes, aparte: indican la dirección de cada variable
  let o = (-2.2, 0)
  let flecha(d, et, anc) = {
    let f = (o.at(0) + d.at(0), o.at(1) + d.at(1))
    line(o, f, stroke: 0.7pt, mark: (end: "stealth", fill: black))
    content(f, et, anchor: anc, padding: 0.06)
  }
  flecha(Q((1, 0, 0)), [$x_1$], "west")
  flecha(Q((0, 1.1, 0)), [$x_2$], "south-west")
  flecha(Q((0, 0, 1)), [$x_3$], "south")
  // aristas ocultas: las del vértice del fondo, abajo a la izquierda
  line(W(0, 1, 0), W(0, 0, 0), stroke: oculto)
  line(W(0, 1, 0), W(1, 1, 0), stroke: oculto)
  line(W(0, 1, 0), W(0, 1, 1), stroke: oculto)
  // cara destacada: la de arriba (plano inclinado 3)
  line(W(0, 0, 1), W(1, 0, 1), W(1, 1, 1), W(0, 1, 1), close: true, fill: azul.lighten(70%), stroke: none)
  // aristas visibles
  for (a, b) in (
    ((0, 0, 0), (1, 0, 0)), ((0, 0, 0), (0, 0, 1)),
    ((1, 0, 0), (1, 1, 0)), ((1, 0, 0), (1, 0, 1)), ((1, 1, 0), (1, 1, 1)),
    ((0, 0, 1), (1, 0, 1)), ((1, 0, 1), (1, 1, 1)), ((1, 1, 1), (0, 1, 1)), ((0, 1, 1), (0, 0, 1)),
  ) { line(W(..a), W(..b), stroke: borde) }
  // arista destacada: la vertical de adelante a la derecha
  line(W(1, 0, 0), W(1, 0, 1), stroke: 2.6pt + verde)
  // vértice destacado: el de atrás a la derecha, abajo
  circle(W(1, 1, 0), radius: 0.11, fill: naranja, stroke: none)
  // rótulos
  let rot(desde, hacia, cuerpo, color, anchor) = {
    line(desde, hacia, stroke: 0.5pt + color)
    content(desde, text(fill: color, cuerpo), anchor: anchor, padding: 0.08)
  }
  let c = V(1, 1, 1)
  let centro = Q(((V(0, 0, 1).at(0) + c.at(0)) / 2, (V(0, 0, 1).at(1) + c.at(1)) / 2, (V(0, 0, 1).at(2) + c.at(2)) / 2))
  rot((centro.at(0) - 2.2, centro.at(1) + 1.2), centro, [cara], azul, "east")
  let m = Q(((V(1, 0, 0).at(0) + V(1, 0, 1).at(0)) / 2, 0, (V(1, 0, 0).at(2) + V(1, 0, 1).at(2)) / 2))
  rot((m.at(0) - 0.8, m.at(1) - 0.7), m, [arista], verde, "east")
  let v = W(1, 1, 0)
  rot((v.at(0) + 0.9, v.at(1) + 0.7), v, [vértice], naranja, "west")
})
