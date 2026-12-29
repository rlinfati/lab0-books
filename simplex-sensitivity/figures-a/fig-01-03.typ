// fig-01-03: combinación convexa y punto extremo en la región del caso (cap. 1)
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
#let segmento = (paint: gris, thickness: 1pt, dash: "dashed")

#cetz.canvas({
  import cetz.draw: *
  // región factible
  line(P(0, 0), P(20, 0), P(10, 20), P(0, 25), close: true, fill: region, stroke: none)
  ejes(30, 45, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // restricciones
  line(P(20, 0), P(0, 40), stroke: 1.2pt + azul)
  line(P(30, 10), P(0, 25), stroke: 1.2pt + naranja)
  line(P(80 / 3, 0), P(0, 40), stroke: 1.2pt + verde)
  // combinación convexa de (0, 25) y (20, 0)
  line(P(0, 25), P(20, 0), stroke: segmento)
  vert((0, 25)); vert((20, 0)); vert((0, 0))
  content(P(0, 25), [$(0, 25)$\ $z = 750$], anchor: "south-west", padding: (left: 0.12, bottom: 0.15))
  content(P(16.8, 0), [$(20, 0)$, $z = 800$], anchor: "south-east", padding: (bottom: 0.12))
  circle(P(10, 12.5), radius: 0.09, fill: gris, stroke: none)
  content(P(10, 12.5), text(fill: gris)[$(10; #"12,5")$: $lambda = 1 slash 2$\ $z = 775$], anchor: "north-east", padding: (right: 0.12, top: 0.1))
  // punto que no es extremo: medio de (0, 25) y (10, 20)
  hueco((5, 22.5), color: naranja)
  content(P(11.5, 39), text(fill: naranja)[$(5; #"22,5")$: no es extremo], anchor: "west")
  line(P(11.2, 38.6), P(5.4, 23.5), stroke: 0.5pt + naranja)
  // punto extremo
  circle(P(10, 20), radius: 0.11, fill: naranja, stroke: none)
  content(P(15.5, 31), text(fill: naranja, weight: "bold")[$(10, 20)$: extremo], anchor: "west")
  line(P(15.2, 30.6), P(10.5, 21), stroke: 0.5pt + naranja)
})
