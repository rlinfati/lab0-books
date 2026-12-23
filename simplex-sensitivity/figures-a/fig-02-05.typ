// fig-02-05: problema no acotado: base {h1, h2} en (0, 0); entra x1 y no hay variable de salida (cap. 2)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.24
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
  // región factible, abierta hacia la derecha (se desvanece)
  line(P(0, 0), P(40, 0), P(40, 25), P(15, 25), P(0, 10), close: true, stroke: none,
    fill: gradient.linear((region, 0%), (region, 65%), (white, 100%)))
  ejes(42, 35, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // restricciones
  line(P(0, 10), P(25, 35), stroke: 1.2pt + azul)
  line(P(0, 25), P(42, 25), stroke: 1.2pt + naranja)
  rotulo((0, 10), (25, 35), 0.36, 0.3, text(fill: azul)[$h_1 = 0$: $-x_1 + x_2 = 10$])
  content(P(41, 25), text(fill: naranja)[$h_2 = 0$: $x_2 = 25$], anchor: "south-east", padding: (bottom: 0.1))
  // entra x1: por el eje x1, sin encontrar ninguna recta
  flecha((0, 0), (40, 0))
  content(P(20, 0), text(fill: naranja)[entra $x_1$: ninguna recta la detiene, $z$ crece sin límite], anchor: "south", padding: (bottom: 0.3))
  // vértices
  vert((0, 10)); vert((15, 25))
  // punto actual
  actual((0, 0))
  content(P(0, 0), text(fill: naranja)[$(0, 0)$, $z = 0$], anchor: "south-west", padding: (left: 0.15, bottom: 0.9))
})
