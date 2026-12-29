// fig-07-01: al aumentar las horas de corte, la recta del corte se desplaza y el óptimo recorre la recta del armado (cap. 7)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.32
#let sy = 0.17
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

#cetz.canvas({
  import cetz.draw: *
  let otra = (paint: azul.lighten(35%), thickness: 1pt, dash: "dashed")
  // región actual (40 h de corte)
  line(P(0, 0), P(20, 0), P(10, 20), P(0, 25), close: true, fill: region, stroke: none)
  ejes(30, 50, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // armado y tableros
  line(P(30, 10), P(0, 25), stroke: 1.2pt + naranja)
  line(P(80 / 3, 0), P(0, 40), stroke: 1.2pt + verde)
  rotulo((0, 25), (30, 10), 0.86, 0.3, text(fill: naranja)[armado])
  rotulo((80 / 3, 0), (0, 40), 0.12, 0.3, text(fill: verde)[tableros])
  // corte: 2 x1 + x2 = b1 con b1 = 25, 40 y 47,5 h
  line(P(12.5, 0), P(0, 25), stroke: otra)
  line(P(20, 0), P(0, 40), stroke: 1.2pt + azul)
  line(P(23.75, 0), P(0, 47.5), stroke: otra)
  rotulo((23.75, 0), (0, 47.5), 0.17, -0.3, text(fill: azul, size: 10pt)[corte con 47,5 h])
  rotulo((20, 0), (0, 40), 0.25, -0.3, text(fill: azul, size: 10pt)[corte con 40 h])
  rotulo((12.5, 0), (0, 25), 0.3, -0.3, text(fill: azul, size: 10pt)[corte con 25 h])
  // el óptimo recorre la recta del armado
  line(P(0, 25), P(9.4, 20.3), stroke: camino, mark: (end: "stealth", fill: naranja, scale: 1.1))
  line(P(10, 20), P(14.4, 17.8), stroke: camino, mark: (end: "stealth", fill: naranja, scale: 1.1))
  vert((0, 25), color: naranja)
  content(P(0, 25), text(10pt)[$(0, 25)$], anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
  circle(P(10, 20), radius: 0.11, fill: naranja, stroke: none)
  content(P(10, 20), text(10pt, fill: naranja, weight: "bold")[$(10, 20)$], anchor: "north-east", padding: (right: 0.12, top: 0.15))
  vert((15, 17.5), color: naranja)
  content(P(18, 27), text(10pt)[$(15; "17,5")$], anchor: "west")
  line(P(17.8, 26.4), P(15.3, 18.3), stroke: 0.5pt)
})
