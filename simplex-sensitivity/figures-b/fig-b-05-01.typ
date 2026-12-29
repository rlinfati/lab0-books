// fig-b-05-01: pan amasado y empanadas; el simplex revisado recorre (0,0) -> (6,0) -> (4,4) (lado B, cap. 5)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.8
#let sy = 0.8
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
  content(P(x1, 0), xl, anchor: "north-east", padding: (top: 0.62, right: 0))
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
  line(P(0, 0), P(6, 0), P(4, 4), P(2, 6), P(0, 6), close: true, fill: region, stroke: none)
  ejes(10, 11, 1, 1, [$x_1$ [lotes de pan/día]], [$x_2$ [lotes de empanadas/día]])
  // restricciones
  line(P(8, 0), P(0, 8), stroke: 1.2pt + azul)
  line(P(6, 0), P(1, 10), stroke: 1.2pt + naranja)
  line(P(0, 6), P(9, 6), stroke: 1.2pt + verde)
  rotulo((8, 0), (0, 8), 0.84, 0.28, text(fill: azul)[horno])
  rotulo((6, 0), (1, 10), 0.86, 0.3, text(fill: naranja)[amasado])
  content(P(9, 6), text(fill: verde)[pino: $x_2 = 6$], anchor: "south-east", padding: (bottom: 0.08))
  // isoutilidad por el óptimo: 30 x1 + 20 x2 = 200
  line(P(3.2, 5.2), P(6.667, 0), stroke: iso)
  content(P(4.6, 5.4), text(fill: gris, size: 10pt)[$z = 200$], anchor: "west")
  line(P(4.5, 5.35), P(3.45, 5.0), stroke: 0.5pt + gris)
  // recorrido
  let tramo(a, b) = line(P(..a), P(..b), stroke: camino, mark: (end: "stealth", fill: naranja, scale: 1.2))
  tramo((0, 0), (5.8, 0))
  tramo((6, 0), (4.1, 3.8))
  paso((3, 0.45), 1)
  paso((5.4, 2.0), 2)
  vert((0, 0)); vert((6, 0)); vert((2, 6)); vert((0, 6))
  content(P(0, 0), text(10pt)[$(0, 0)$, $z = 0$], anchor: "south-west", padding: (left: 0.15, bottom: 0.25))
  content(P(8.2, 2.2), text(10pt)[$(6, 0)$, $z = 180$], anchor: "west")
  line(P(8.15, 2.05), P(6.12, 0.12), stroke: 0.5pt)
  circle(P(4, 4), radius: 0.11, fill: naranja, stroke: none)
  content(P(4, 4), text(10pt, fill: naranja, weight: "bold")[óptimo $(4, 4)$, $z = 200$], anchor: "west", padding: (left: 0.25))
  content(P(1.8, 3), text(fill: naranja.darken(20%), size: 10pt)[región\ factible], anchor: "center")
})
