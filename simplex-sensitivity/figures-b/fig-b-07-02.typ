// fig-b-07-02: embotelladora; rango de la utilidad del jugo como giro de la isoutilidad alrededor de (9, 3) (lado B, cap. 7)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.75
#let sy = 0.75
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
  ejes(15, 13, 2, 2, [$x_1$ [miles de botellas de jugo/día]], [$x_2$ [miles de botellas de agua/día]])
  line(P(12, 0), P(0, 12), stroke: 1.2pt + azul)
  line(P(10, 0), P(6, 12), stroke: 1.2pt + naranja)
  line(P(14.5, 5.17), P(0, 10), stroke: 1.2pt + verde)
  rotulo((0, 12), (12, 0), 0.12, 0.3, text(fill: azul)[llenadora])
  content(P(6, 12), text(fill: naranja)[concentrado], anchor: "south", padding: (bottom: 0.08))
  rotulo((0, 10), (14.5, 5.17), 0.88, 0.3, text(fill: verde)[cajas])
  // isoutilidades por (9, 3) con c2 = 40: c1 = 55, 70 y 95 (segmentos de largo fijo)
  for (c1, l) in ((55, 6.5), (70, 5), (95, 3.5)) {
    let n = calc.sqrt(40 * 40 + c1 * c1)
    let (dx, dy) = (40 / n * l, -c1 / n * l)
    line(P(9 - dx, 3 - dy), P(9 + dx * 0.55, 3 + dy * 0.55), stroke: iso)
    content(P(9 - dx, 3 - dy), text(9pt, fill: gris)[#box(fill: white, inset: 1pt)[$c_1 = #c1$]], anchor: "south-east", padding: (right: 0.02, bottom: 0.02))
  }
  vert((0, 0)); vert((10, 0)); vert((3, 9)); vert((0, 10))
  circle(P(9, 3), radius: 0.11, fill: naranja, stroke: none)
  content(P(9, 3), text(10pt, fill: naranja, weight: "bold")[$(9, 3)$], anchor: "west", padding: (left: 0.3))
  content(P(9.3, 12.5), text(10pt)[isoutilidad con $c_1 = 40$:\ paralela a la llenadora;\ con $c_1 = 120$:\ paralela al concentrado], anchor: "north-west")
  content(P(3.5, 3), text(fill: naranja.darken(20%), size: 10pt)[región\ factible], anchor: "center")
})
