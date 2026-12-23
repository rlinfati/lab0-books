// fig-05-02: el cuadrilátero de Klee-Minty y el recorrido del simplex por sus cuatro vértices (cap. 5)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.75
#let sy = 0.2
#let P(x, y) = (x * sx, y * sy)
#let num(v) = { let s = str(v).replace(".", ","); if v >= 1000 { s.slice(0, s.len() - 3) + "." + s.slice(s.len() - 3) } else { s } }
#let ejes(x1, y1, dx, dy, xl, yl, x0: 0, y0: 0) = {
  import cetz.draw: *
  line(P(x0, 0), P(x1, 0), mark: (end: "stealth", fill: black), stroke: 0.7pt)
  line(P(0, y0), P(0, y1), mark: (end: "stealth", fill: black), stroke: 0.7pt)
  let x = x0
  while x <= x1 - dx / 2 { if x != 0 { line(P(x, 0), (rel: (0, -0.1))); content((rel: (0, -0.25)), text(9pt, num(x))) }; x += dx }
  let y = y0
  while y <= y1 - dy / 2 { if y != 0 { line(P(0, y), (rel: (-0.1, 0))); content((rel: (-0.3, 0)), text(9pt, num(y))) }; y += dy }
  content((rel: (0, 0), to: P(0, 0)), text(9pt)[0], anchor: "north-east", padding: 0.08)
  content(P(x1, 0), xl, anchor: "north-east", padding: (top: 0.45, right: 0))
  content(P(0, y1), yl, anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
}
#let vert(p, color: azul) = cetz.draw.circle(P(..p), radius: 0.075, fill: color, stroke: none)
#let hueco(p, color: azul) = cetz.draw.circle(P(..p), radius: 0.09, fill: white, stroke: 1pt + color)
// etiqueta paralela a la recta que pasa por a y b, en la fracción t, desplazada d cm (d > 0: sobre el texto; d < 0: bajo el texto)
#let rotulo(a, b, t, d, cuerpo) = {
  let (ax, ay) = P(..a)
  let (bx, by) = P(..b)
  let ang = calc.atan2(bx - ax, by - ay)
  if ang > 90deg or ang < -90deg { ang = ang + 180deg }
  let (px, py) = (ax + t * (bx - ax), ay + t * (by - ay))
  cetz.draw.content((px - d * calc.sin(ang), py + d * calc.cos(ang)), cuerpo, angle: ang, anchor: "center")
}
#let iso = (paint: gris, thickness: 1pt, dash: "dashed")
#let camino = (paint: naranja, thickness: 1.8pt)

// número de iteración en un círculo
#let paso(p, n) = {
  cetz.draw.circle(P(..p), radius: 0.2, fill: white, stroke: 0.8pt + naranja)
  cetz.draw.content(P(..p), text(9pt, fill: naranja, weight: "bold", str(n)))
}

#cetz.canvas({
  import cetz.draw: *
  line(P(0, 0), P(5, 0), P(5, 5), P(0, 25), close: true, fill: region, stroke: none)
  ejes(9, 29, 1, 5, [$x_1$], [$x_2$], )
  // restricciones
  line(P(5, 0), P(5, 27), stroke: 1.2pt + azul)
  line(P(25 / 4, 0), P(0, 25), stroke: 1.2pt + naranja)
  content(P(5, 27), text(fill: azul)[$x_1 = 5$], anchor: "south", padding: (bottom: 0.08))
  rotulo((25 / 4, 0), (0, 25), 0.62, 0.45, text(fill: naranja)[$4 x_1 + x_2 = 25$])
  // isoutilidad por el óptimo: 2 x1 + x2 = 25
  line(P(0, 25), P(9, 7), stroke: iso)
  content(P(9, 7), text(fill: gris, size: 10pt)[$z = 25$], anchor: "west", padding: (left: 0.08))
  // recorrido del simplex
  let tramo(a, b) = line(P(..a), P(..b), stroke: camino, mark: (end: "stealth", fill: naranja, scale: 1.2))
  tramo((0, 0), (4.85, 0))
  tramo((5, 0), (5, 4.4))
  tramo((5, 5), (0.15, 24.4))
  paso((3.6, 1.7), 1)
  paso((4.35, 2.6), 2)
  paso((2.2, 12.6), 3)
  // vértices
  vert((0, 0)); vert((5, 0)); vert((5, 5))
  content(P(0, 0), text(10pt)[$(0, 0)$, $z = 0$], anchor: "south-west", padding: (left: 0.15, bottom: 0.08))
  content(P(6.7, 2.2), text(10pt)[$(5, 0)$, $z = 10$], anchor: "west")
  line(P(6.65, 2.0), P(5.12, 0.2), stroke: 0.5pt)
  content(P(5.15, 5.3), text(10pt)[$(5, 5)$, $z = 15$], anchor: "south-west")
  circle(P(0, 25), radius: 0.11, fill: naranja, stroke: none)
  content(P(0, 25), text(10pt, fill: naranja, weight: "bold")[óptimo $(0, 25)$, $z = 25$], anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
})
