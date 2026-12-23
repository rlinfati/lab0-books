// fig-04-02: graficar una restricción paso a paso (cap. 4)
#import "/_typst/common/figure-style.typ": *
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
// etiqueta paralela a la recta que pasa por a y b, en la fracción t, desplazada d cm (d > 0: sobre el texto; d < 0: bajo el texto)
#let rotulo(a, b, t, d, cuerpo) = {
  let (ax, ay) = P(..a)
  let (bx, by) = P(..b)
  let ang = calc.atan2(bx - ax, by - ay)
  if ang > 90deg or ang < -90deg { ang = ang + 180deg }
  let (px, py) = (ax + t * (bx - ax), ay + t * (by - ay))
  cetz.draw.content((px - d * calc.sin(ang), py + d * calc.cos(ang)), cuerpo, angle: ang, anchor: "center")
}


#cetz.canvas({
  import cetz.draw: *
  // semiplano del origen (dentro del cuadro dibujado)
  line(P(0, 0), P(20, 0), P(0, 40), close: true, fill: region, stroke: none)
  ejes(30, 45, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  line(P(20, 0), P(0, 40), stroke: 1.4pt + azul)
  rotulo((20, 0), (0, 40), 0.6, 0.42, text(fill: azul)[corte: $2 x_1 + x_2 = 40$])
  // flechas perpendiculares (en el dibujo) hacia el lado factible
  let (nx, ny) = (2 / sx, 1 / sy)
  let n = calc.sqrt(nx * nx + ny * ny)
  for p in ((15, 10), (10, 20), (5, 30)) {
    let (px, py) = P(..p)
    line((px, py), (px - 0.6 * nx / n, py - 0.6 * ny / n), mark: (end: "stealth", fill: azul), stroke: 0.9pt + azul)
  }
  // cortes con los ejes
  vert((20, 0)); vert((0, 40))
  content(P(20, 0), [$(20, 0)$], anchor: "south-west", padding: 0.12)
  content(P(0, 40), [$(0, 40)$], anchor: "west", padding: (left: 0.2))
  // punto de prueba
  circle(P(0, 0), radius: 0.1, fill: naranja, stroke: none)
  content(P(1.5, 4), box(fill: white, inset: 3pt, text(fill: naranja)[punto de prueba $(0, 0)$:\ $2 dot 0 + 0 = 0 <= 40$ ✓]), anchor: "south-west")
  line(P(1.5, 4.5), P(0.4, 0.8), stroke: 0.6pt + naranja, mark: (end: "stealth", fill: naranja))
})
