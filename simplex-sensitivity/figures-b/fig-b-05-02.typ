// fig-b-05-02: alimento para salmones; tres bases: óptima (6,3), factible (7,2) y no factible (33/5, 14/5) (lado B, cap. 5)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.6
#let sy = 0.6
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
  line(P(0, 0), P(8, 0), P(7, 2), P(6, 3), P(0, 5), close: true, fill: region, stroke: none)
  ejes(16, 12, 2, 2, [$x_1$ [t de engorda/día]], [$x_2$ [t de inicio/día]])
  line(P(9, 0), P(0, 9), stroke: 1.2pt + azul)
  line(P(15, 0), P(0, 5), stroke: 1.2pt + naranja)
  line(P(8, 0), P(2.5, 11), stroke: 1.2pt + verde)
  rotulo((9, 0), (0, 9), 0.72, 0.3, text(fill: azul)[extrusora: $h_1 = 0$])
  rotulo((15, 0), (0, 5), 0.2, 0.3, text(fill: naranja)[secador: $h_2 = 0$])
  rotulo((8, 0), (2.5, 11), 0.8, 0.3, text(fill: verde)[enfriador: $h_3 = 0$])
  // isoutilidad por el óptimo: 40 x1 + 50 x2 = 390
  line(P(3.5, 5), P(9.75, 0), stroke: iso)
  content(P(9.75, 0.3), text(fill: gris, size: 10pt)[$z = 390$], anchor: "south-west")
  vert((0, 0)); vert((8, 0)); vert((0, 5))
  vert((7, 2), color: naranja)
  content(P(11.5, 3.2), text(10pt)[b) $(7, 2)$, $z = 380$:\ factible, no óptima], anchor: "west")
  line(P(11.45, 3.0), P(7.2, 2.05), stroke: 0.5pt)
  hueco((6.6, 2.8), color: naranja)
  content(P(9.5, 6.4), text(10pt)[c) (6,6; 2,8), $z = 404$:\ no factible, $h_1 < 0$], anchor: "west")
  line(P(9.45, 6.1), P(6.75, 3.0), stroke: 0.5pt)
  circle(P(6, 3), radius: 0.11, fill: naranja, stroke: none)
  content(P(6.2, 3), text(10pt, fill: naranja, weight: "bold")[a) óptima:\ $(6, 3)$, $z = 390$], anchor: "north-east", padding: (right: 0.15, top: 0.2))
  content(P(2.0, 0.9), text(fill: naranja.darken(20%), size: 10pt)[región\ factible], anchor: "center")
})
