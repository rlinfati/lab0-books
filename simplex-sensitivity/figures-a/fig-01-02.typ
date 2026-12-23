// fig-01-02: región factible del caso con el contrato x1 >= 12; el origen queda fuera (cap. 1)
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

#cetz.canvas({
  import cetz.draw: *
  // región sin el contrato (tenue) y región con el contrato
  line(P(0, 0), P(20, 0), P(10, 20), P(0, 25), close: true, fill: claro.lighten(50%), stroke: none)
  line(P(12, 0), P(20, 0), P(12, 16), close: true, fill: region, stroke: none)
  ejes(30, 45, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // restricciones
  line(P(20, 0), P(0, 40), stroke: 1.2pt + azul)
  line(P(30, 10), P(0, 25), stroke: 1.2pt + naranja)
  line(P(80 / 3, 0), P(0, 40), stroke: 1.2pt + verde)
  line(P(12, 0), P(12, 42), stroke: 1.2pt + morado)
  rotulo((20, 0), (0, 40), 0.72, -0.3, text(fill: azul)[corte])
  rotulo((0, 25), (30, 10), 0.85, 0.3, text(fill: naranja)[armado])
  rotulo((80 / 3, 0), (0, 40), 0.18, 0.3, text(fill: verde)[tableros])
  content(P(12, 42), text(fill: morado)[contrato: $x_1 = 12$], anchor: "west", padding: (left: 0.15))
  // lado factible del contrato
  line(P(12, 36), P(16, 36), stroke: 1pt + morado, mark: (end: "stealth", fill: morado))
  content(P(16, 36), text(fill: morado, size: 10pt)[$x_1 >= 12$], anchor: "west", padding: (left: 0.1))
  // vértices de la región nueva
  vert((12, 0)); vert((20, 0)); vert((12, 16))
  content(P(12, 16), [$(12, 16)$], anchor: "east", padding: (right: 0.15))
  content(P(12, 0), [$(12, 0)$], anchor: "south-west", padding: (left: 0.1, bottom: 0.1))
  content(P(20, 0), [$(20, 0)$], anchor: "south-west", padding: (left: 0.12, bottom: 0.1))
  content(P(15, 5), text(fill: naranja.darken(20%), size: 10pt)[región\ factible], anchor: "center")
  content(P(5.5, 11), text(fill: gris, size: 10pt)[región sin\ el contrato], anchor: "center")
  // el origen, fuera
  hueco((0, 0), color: morado)
  content(P(0.6, 1.2), text(fill: morado, size: 10pt)[$(0, 0)$: fuera de la región], anchor: "south-west")
})
