// fig-04-09: vértice degenerado en el ejemplo de bebidas (cap. 4)
#import "/_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.75
#let sy = 0.6
#let P(x, y) = (x * sx, y * sy)
#let num(v) = { let s = str(v).replace(".", ",").replace("-", "−"); if v >= 1000 { s.slice(0, s.len() - 3) + "." + s.slice(s.len() - 3) } else { s } }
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


#let iso = (paint: naranja, thickness: 1pt, dash: "dashed")

#set text(10pt)
#cetz.canvas({
  import cetz.draw: *
  line(P(0, 0), P(6, 0), P(4, 6), P(0, 6), close: true, fill: region, stroke: none)
  ejes(12, 12, 1, 1, [$x_1$ [miles de botellas de naranja/día]], [$x_2$ [miles de botellas de limonada/día]])
  line(P(10, 0), P(0, 10), stroke: 1.2pt + verde)
  line(P(6, 0), P(2, 12), stroke: 1.2pt + azul)
  line(P(0, 6), P(12, 6), stroke: 1.2pt + morado)
  line(P(8.5, 0), P(0, 34 / 3), stroke: iso)
  rotulo((10, 0), (0, 10), 0.2, 0.35, text(fill: verde)[embotellado: $x_1 + x_2 = 10$])
  rotulo((6, 0), (2, 12), 0.32, -0.6, text(fill: azul)[azúcar:\ $30 x_1 + 10 x_2 = 180$])
  content(P(12, 6), text(fill: morado)[limón: $x_2 = 6$], anchor: "south-east", padding: 0.08)
  rotulo((8.5, 0), (0, 34 / 3), 0.9, 0.32, text(fill: naranja)[$z = 680$])
  // vértices
  vert((0, 0)); vert((6, 0)); vert((0, 6))
  content(P(0, 0), [$(0, 0)$, $z = 0$], anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
  content(P(6.15, 0.1), text(9.5pt)[$(6, 0)$\ $z = 480$], anchor: "south-west")
  content(P(0, 6), [$(0, 6)$\ $z = 360$], anchor: "north-west", padding: (left: 0.15, top: 0.12))
  circle(P(4, 6), radius: 0.12, fill: naranja, stroke: none)
  content(P(4.6, 7.8), text(fill: naranja, weight: "bold")[$(4, 6)$, $z = 680$:\ tres rectas en un mismo vértice], anchor: "south-west")
  line(P(4.55, 7.85), P(4.1, 6.2), stroke: 0.6pt + naranja, mark: (end: "stealth", fill: naranja))
})
