// fig-b-04-02: poliedro de tres variables (escritorios, estantes y veladores; lado B, cap. 4)
#import "/_typst/common/figure-style.typ": *
#show: figura

// proyección oblicua simple: x1 hacia el lector (abajo a la izquierda), x2 a la derecha, x3 hacia arriba
#let e1 = (-0.2, -0.16)
#let e2 = (0.2, -0.05)
#let e3 = (0, 0.5)
#let Q(x1, x2, x3) = (x1 * e1.at(0) + x2 * e2.at(0) + x3 * e3.at(0), x1 * e1.at(1) + x2 * e2.at(1) + x3 * e3.at(1))

#let A = Q(0, 0, 0)
#let B = Q(20, 0, 0)
#let C = Q(10, 20, 0)
#let D = Q(0, 25, 0)
#let E = Q(0, 0, 6)
#let F = Q(17, 0, 6)
#let G = Q(8, 18, 6)
#let H = Q(0, 22, 6)

#set text(9.5pt)
#cetz.canvas({
  import cetz.draw: *
  let oculta = (paint: gris, thickness: 0.8pt, dash: "dashed")
  let arista = 1.1pt + azul
  let eje = 0.6pt + gris
  // ejes: tramo dentro del sólido punteado, fuera continuo con flecha
  line(B, Q(26, 0, 0), stroke: eje, mark: (end: "stealth", fill: gris))
  line(D, Q(0, 31, 0), stroke: eje, mark: (end: "stealth", fill: gris))
  line(E, Q(0, 0, 8.3), stroke: eje, mark: (end: "stealth", fill: gris))
  content(Q(26, 0, 0), [$x_1$ [escritorios/semana]], anchor: "north-east", padding: 0.1)
  content(Q(0, 31, 0), [$x_2$ [estantes/semana]], anchor: "north-west", padding: 0.1)
  content(Q(0, 0, 8.3), [$x_3$ [veladores/semana]], anchor: "south", padding: 0.1)
  // aristas ocultas (caras x1 = 0, x2 = 0 y x3 = 0)
  line(A, B, stroke: oculta)
  line(A, D, stroke: oculta)
  line(A, E, stroke: oculta)
  // caras visibles, semitransparentes
  line(B, C, G, F, close: true, fill: azul.transparentize(82%), stroke: none)
  line(C, D, H, G, close: true, fill: verde.transparentize(80%), stroke: none)
  line(E, F, G, H, close: true, fill: region.transparentize(15%), stroke: none)
  // aristas visibles
  for (p, q) in ((B, C), (C, D), (D, H), (B, F), (C, G), (E, F), (F, G), (G, H), (H, E)) {
    line(p, q, stroke: arista)
  }
  // nombres de las caras
  content(Q(13.75, 9.5, 3), text(fill: azul)[corte], anchor: "center")
  content(Q(3, 22.5, 2), text(fill: verde)[armado], anchor: "center")
  content(Q(10, 4, 6), text(fill: naranja.darken(20%))[veladores: $x_3 = 6$], anchor: "center")
  // vértices con su z
  for (p, a, t) in (
    (A, "south-west", text(fill: gris)[A $(0, 0, 0)$, $z = 0$]),
    (B, "north", [B $(20, 0, 0)$, $z = 800$]),
    (C, "north-west", [C $(10, 20, 0)$, $z = 1.000$]),
    (D, "south-west", [D $(0, 25, 0)$, $z = 750$]),
    (E, "south-east", [E $(0, 0, 6)$, $z = 180$]),
    (F, "east", [F $(17, 0, 6)$, $z = 860$]),
    (H, "south-west", [H $(0, 22, 6)$, $z = 840$]),
  ) {
    circle(p, radius: 0.06, fill: azul, stroke: none)
    content(p, t, anchor: a, padding: 0.12)
  }
  // óptimo
  circle(G, radius: 0.1, fill: naranja, stroke: none)
  line(G, Q(12, 21, 9), stroke: 1.2pt + naranja, mark: (end: "stealth", fill: naranja))
  content(Q(12, 21, 9), text(fill: naranja)[mejora $(40, 30, 30)$], anchor: "south-east", padding: 0.08)
  content((5.6, 3.1), text(fill: naranja)[G: $x^* = (8, 18, 6)$\ $z^* = 1.040$ M\$/semana], anchor: "west")
  line((5.55, 3.0), G, stroke: 0.6pt + naranja, mark: (end: "stealth", fill: naranja))
})
