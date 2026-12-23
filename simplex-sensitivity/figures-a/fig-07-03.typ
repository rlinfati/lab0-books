// fig-07-03: restricción nueva x1 >= 12; el simplex dual baja por la recta del corte hasta (12, 16) (cap. 7)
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
  // región sin el contrato (tenue) y con el contrato; sin los tableros, que no limitan
  line(P(0, 0), P(20, 0), P(10, 20), P(0, 25), close: true, fill: claro.lighten(50%), stroke: none)
  line(P(12, 0), P(20, 0), P(12, 16), close: true, fill: region, stroke: none)
  ejes(30, 45, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // restricciones
  line(P(20, 0), P(0, 40), stroke: 1.2pt + azul)
  line(P(30, 10), P(0, 25), stroke: 1.2pt + naranja)
  line(P(12, 0), P(12, 42), stroke: 1.2pt + morado)
  rotulo((20, 0), (0, 40), 0.15, 0.3, text(fill: azul)[corte: $2 x_1 + x_2 = 40$])
  rotulo((0, 25), (30, 10), 0.85, 0.3, text(fill: naranja)[armado])
  content(P(12, 42), text(fill: morado)[contrato: $x_1 = 12$], anchor: "west", padding: (left: 0.15))
  line(P(12, 36), P(16, 36), stroke: 1pt + morado, mark: (end: "stealth", fill: morado))
  content(P(16, 36), text(fill: morado, size: 10pt)[$x_1 >= 12$], anchor: "west", padding: (left: 0.1))
  // el simplex dual: de (10, 20) a (12, 16) por la recta del corte
  line(P(10, 20), P(11.75, 16.5), stroke: camino, mark: (end: "stealth", fill: naranja, scale: 1.1))
  hueco((10, 20), color: naranja)
  content(P(14, 27), text(10pt)[$(10, 20)$, $z = "1.000"$:\ fuera de la región], anchor: "west")
  line(P(13.9, 26), P(10.3, 20.7), stroke: 0.5pt)
  circle(P(12, 16), radius: 0.11, fill: naranja, stroke: none)
  content(P(12, 16), text(10pt, fill: naranja, weight: "bold")[$(12, 16)$, $z = 960$], anchor: "north-east", padding: (right: 0.15, top: 0.1))
  vert((12, 0)); vert((20, 0))
  content(P(15, 5), text(fill: naranja.darken(20%), size: 10pt)[región\ factible], anchor: "center")
})
