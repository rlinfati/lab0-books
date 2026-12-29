// fig-b-06-01: colaciones del casino; óptimo (8, 6) y plan (4, 8) de la cota inferior (lado B, cap. 6)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.5
#let sy = 0.5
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
  line(P(0, 0), P(12, 0), P(8, 6), P(4, 8), P(0, 8), close: true, fill: region, stroke: none)
  ejes(23, 17, 2, 2, [$x_1$ [cientos de normales/día]], [$x_2$ [cientos de especiales/día]])
  line(P(20, 0), P(0, 10), stroke: 1.2pt + azul)
  line(P(12, 0), P(2, 15), stroke: 1.2pt + naranja)
  line(P(0, 8), P(20, 8), stroke: 1.2pt + verde)
  rotulo((20, 0), (0, 10), 0.25, 0.3, text(fill: azul)[cocina: $x_1 + 2 x_2 = 20$])
  rotulo((12, 0), (2, 15), 0.88, 0.3, text(fill: naranja)[armado])
  content(P(20, 8), text(fill: verde)[especiales: $x_2 = 8$], anchor: "south-east", padding: (bottom: 0.08))
  // isoutilidad por el óptimo: 40 x1 + 60 x2 = 680
  line(P(17, 0), P(2, 10), stroke: iso)
  content(P(2, 10), text(fill: gris, size: 10pt)[$z = 680$], anchor: "south", padding: (bottom: 0.08))
  vert((0, 0)); vert((12, 0)); vert((0, 8))
  circle(P(4, 8), radius: 0.09, fill: azul, stroke: none)
  content(P(8, 11.5), text(10pt)[plan $(4, 8)$, $z = 640$], anchor: "west")
  line(P(7.8, 11.4), P(4.25, 8.2), stroke: 0.5pt)
  circle(P(8, 6), radius: 0.11, fill: naranja, stroke: none)
  content(P(8, 6.4), text(10pt, fill: naranja, weight: "bold")[óptimo $(8, 6)$, $z = 680$], anchor: "west", padding: (left: 0.3))
  content(P(4.5, 3), text(fill: naranja.darken(20%), size: 10pt)[región\ factible], anchor: "center")
})
