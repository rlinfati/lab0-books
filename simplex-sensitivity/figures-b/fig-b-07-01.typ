// fig-b-07-01: embotelladora; la recta de la llenadora se desplaza y el óptimo recorre la recta del concentrado (lado B, cap. 7)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.55
#let sy = 0.55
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
  line(P(0, 0), P(10, 0), P(9, 3), P(3, 9), P(0, 10), close: true, fill: region, stroke: none)
  ejes(17, 13, 2, 2, [$x_1$ [miles de botellas de jugo/día]], [$x_2$ [miles de botellas de agua/día]])
  // restricciones (llenadora con 12 h)
  line(P(12, 0), P(0, 12), stroke: 1.2pt + azul)
  line(P(10, 0), P(6, 12), stroke: 1.2pt + naranja)
  line(P(16.5, 4.5), P(0, 10), stroke: 1.2pt + verde)
  // la llenadora con 13, 15 y 16 h
  let des = (paint: azul, thickness: 0.8pt, dash: "dashed")
  line(P(13, 0), P(3, 10), stroke: des)
  line(P(15, 0), P(4, 11), stroke: des)
  line(P(16, 0), P(5, 11), stroke: des)
  content(P(12, 0), text(9pt, fill: azul)[12], anchor: "south-east", padding: (right: 0.1, bottom: 0.05))
  content(P(13, 0), text(9pt, fill: azul)[13], anchor: "south-west", padding: (left: 0.05, bottom: 0.05))
  content(P(15, 0), text(9pt, fill: azul)[15], anchor: "south-west", padding: (left: 0.05, bottom: 0.05))
  content(P(16, 0), text(9pt, fill: azul)[16], anchor: "south-west", padding: (left: 0.05, bottom: 0.05))
  rotulo((0, 12), (12, 0), 0.1, 0.3, text(fill: azul)[llenadora])
  content(P(6, 12), text(fill: naranja)[concentrado], anchor: "south", padding: (bottom: 0.08))
  rotulo((0, 10), (16.5, 4.5), 0.9, 0.3, text(fill: verde)[cajas])
  // recorrido del óptimo por la recta del concentrado
  line(P(9, 3), P(7.62, 7.13), stroke: camino, mark: (end: "stealth", fill: naranja, scale: 1.1))
  vert((0, 0)); vert((10, 0)); vert((3, 9)); vert((0, 10))
  circle(P(9, 3), radius: 0.11, fill: naranja, stroke: none)
  content(P(9, 3), text(10pt, fill: naranja, weight: "bold")[$(9, 3)$, $z = 750$], anchor: "north-east", padding: (right: 0.25, top: 0.05))
  circle(P(8.5, 4.5), radius: 0.075, fill: naranja, stroke: none)
  content(P(11.5, 2.2), text(10pt)[#box(fill: white, inset: 1.5pt)[13 h: (8,5; 4,5), $z = 775$]], anchor: "west")
  line(P(11.45, 2.4), P(8.7, 4.4), stroke: 0.5pt)
  circle(P(7.5, 7.5), radius: 0.11, fill: naranja, stroke: none)
  content(P(11.3, 8.4), text(10pt)[#box(fill: white, inset: 1.5pt)[15 y 16 h: (7,5; 7,5), $z = 825$]], anchor: "west")
  line(P(11.25, 8.3), P(7.7, 7.55), stroke: 0.5pt)
  hueco((7, 9), color: naranja)
  content(P(9.3, 11.9), text(10pt)[#box(fill: white, inset: 1.5pt)[16 h, misma base: $(7, 9)$, $h_3 < 0$]], anchor: "west")
  line(P(9.25, 11.7), P(7.15, 9.15), stroke: 0.5pt)
  content(P(4, 3.5), text(fill: naranja.darken(20%), size: 10pt)[región factible\ con 12 h], anchor: "center")
})
