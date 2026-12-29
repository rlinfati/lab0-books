// fig-01-01: región factible del caso, con la recta de isoutilidad por el óptimo (cap. 1)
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
  // región factible
  line(P(0, 0), P(20, 0), P(10, 20), P(0, 25), close: true, fill: region, stroke: none)
  ejes(30, 45, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // restricciones
  line(P(20, 0), P(0, 40), stroke: 1.2pt + azul)
  line(P(30, 10), P(0, 25), stroke: 1.2pt + naranja)
  line(P(80 / 3, 0), P(0, 40), stroke: 1.2pt + verde)
  rotulo((20, 0), (0, 40), 0.3, -0.34, text(fill: azul)[corte: $2 x_1 + x_2 = 40$])
  rotulo((0, 25), (30, 10), 0.8, 0.3, text(fill: naranja)[armado: $x_1 + 2 x_2 = 50$])
  rotulo((80 / 3, 0), (0, 40), 0.7, 0.32, text(fill: verde)[tableros: $3 x_1 + 2 x_2 = 80$])
  // isoutilidad por el óptimo: 40 x1 + 30 x2 = 1.000
  line(P(25, 0), P(6, 76 / 3), stroke: iso)
  content(P(26.6, 5.5), text(fill: gris, size: 10pt)[isoutilidad\ $z = 1.000$], anchor: "west")
  line(P(26.4, 5), P(23.4, 2.3), stroke: 0.5pt + gris)
  // vértices
  vert((0, 0)); vert((20, 0)); vert((0, 25))
  content(P(0, 0), [$(0, 0)$, $z = 0$], anchor: "south-west", padding: (left: 0.15, bottom: 0.12))
  content(P(17.8, 0), [$(20, 0)$, $z = 800$], anchor: "south-east", padding: (bottom: 0.12))
  content(P(0, 25), [$(0, 25)$\ $z = 750$], anchor: "south-west", padding: (left: 0.12, bottom: 0.08))
  circle(P(10, 20), radius: 0.11, fill: naranja, stroke: none)
  content(P(9.3, 19.3), text(fill: naranja, weight: "bold")[$(10, 20)$\ $z = 1.000$], anchor: "north-east")
})
