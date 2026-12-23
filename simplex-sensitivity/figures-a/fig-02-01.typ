// fig-02-01: tabla inicial del simplex: base {h1, h2, h3} en (0, 0); entra x1, sale h1 (cap. 2)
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
  content(P(x1, 0), xl, anchor: "north-east", padding: (top: 0.55, right: 0))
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
#let sale = 2.8pt   // grosor de la recta de la variable que sale
// punto actual del simplex
#let actual(p) = cetz.draw.circle(P(..p), radius: 0.12, fill: naranja, stroke: none)
// flecha de la variable que entra, de a a b, desplazada off cm hacia la izquierda del avance (dentro de la región)
#let flecha(a, b, off: 0.13) = {
  let (ax, ay) = P(..a)
  let (bx, by) = P(..b)
  let l = calc.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay))
  let (nx, ny) = (-(by - ay) / l * off, (bx - ax) / l * off)
  cetz.draw.line((ax + nx, ay + ny), (bx + nx, by + ny), stroke: camino, mark: (end: "stealth", fill: naranja, scale: 1.1))
}

#cetz.canvas({
  import cetz.draw: *
  // marco invisible: mismo tamaño en todas las figuras de la secuencia
  rect((-1.0, -1.25), (10.3, 8.4), stroke: none)
  // región factible
  line(P(0, 0), P(20, 0), P(10, 20), P(0, 25), close: true, fill: region, stroke: none)
  ejes(30, 45, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // restricciones (la que sale, más gruesa)
  line(P(20, 0), P(0, 40), stroke: sale + azul)
  line(P(30, 10), P(0, 25), stroke: 1.2pt + naranja)
  line(P(80 / 3, 0), P(0, 40), stroke: 1.2pt + verde)
  rotulo((20, 0), (0, 40), 0.3, -0.4, text(fill: azul)[corte: $h_1 = 0$])
  rotulo((0, 25), (30, 10), 0.8, 0.3, text(fill: naranja)[armado: $h_2 = 0$])
  rotulo((80 / 3, 0), (0, 40), 0.55, 0.32, text(fill: verde)[tableros: $h_3 = 0$])
  // entra x1: por el eje x1 hasta la primera recta
  flecha((0, 0), (20, 0))
  content(P(10, 0), text(fill: naranja)[entra $x_1$], anchor: "south", padding: (bottom: 0.3))
  // razones: 20 (corte) y 26,7 (tableros); la de armado (50) queda fuera del gráfico
  hueco((80 / 3, 0), color: verde)
  content(P(80 / 3, 0), text(9pt, fill: verde)[26,7], anchor: "south-west", padding: (left: 0.1, bottom: 0.1))
  content(P(19.6, 3), text(fill: azul, weight: "bold")[sale $h_1$], anchor: "west")
  // otros vértices
  vert((20, 0)); vert((10, 20)); vert((0, 25))
  // punto actual
  actual((0, 0))
  content(P(0, 0), text(fill: naranja)[$(0, 0)$, $z = 0$], anchor: "south-west", padding: (left: 0.15, bottom: 0.55))
})
