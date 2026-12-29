// fig-b-03-01: forraje: recorrido del simplex dual (0,0) -> (4,0) -> (8/3,8/3) -> (2,4) (lado B, cap. 3)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.62
#let sy = 0.55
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
// paso del recorrido de a a b, acortado en los extremos para no tapar los puntos
#let paso(a, b, estilo: camino) = {
  let (ax, ay) = P(..a)
  let (bx, by) = P(..b)
  let (dx, dy) = (bx - ax, by - ay)
  let n = calc.sqrt(dx * dx + dy * dy)
  let e = 0.16
  cetz.draw.line((ax + e * dx / n, ay + e * dy / n), (bx - e * dx / n, by - e * dy / n), stroke: estilo,
    mark: (end: "stealth", fill: estilo.paint, scale: 0.8))
}

#cetz.canvas({
  import cetz.draw: *
  // región factible (no acotada): sobre las tres rectas, recortada en el marco
  line(P(0, 10), P(0, 8), P(2, 4), P(4, 2), P(8, 0), P(10, 0), P(10, 10), close: true, fill: region, stroke: none)
  ejes(11, 11, 1, 1, [$x_1$ [t de heno/semana]], [$x_2$ [t de ensilaje/semana]])
  // restricciones
  line(P(4, 0), P(0, 8), stroke: 1.2pt + azul)
  line(P(6, 0), P(0, 6), stroke: 1.2pt + naranja)
  line(P(8, 0), P(0, 4), stroke: 1.2pt + verde)
  content(P(0.15, 8.2), text(fill: azul, size: 10pt)[proteína], anchor: "west")
  content(P(7.3, 1.05), text(fill: naranja, size: 10pt)[energía], anchor: "west")
  line(P(7.2, 1.0), P(5.55, 0.5), stroke: 0.5pt + naranja)
  content(P(8.1, 0.1), text(fill: verde, size: 10pt)[fibra], anchor: "south-west")
  // isocosto por el óptimo: 90 x1 + 60 x2 = 420
  line(P(14 / 3, 0), P(0, 7), stroke: iso)
  // recorrido del simplex dual
  paso((0, 0), (4, 0))
  paso((4, 0), (8 / 3, 8 / 3))
  paso((8 / 3, 8 / 3), (2, 4))
  hueco((0, 0), color: naranja); hueco((4, 0), color: naranja); hueco((8 / 3, 8 / 3), color: naranja)
  circle(P(2, 4), radius: 0.11, fill: naranja, stroke: none)
  content(P(5.4, 1.9), text(size: 10pt)[$(4, 0)$, $z = 360$], anchor: "west")
  line(P(5.3, 1.9), P(4.12, 0.15), stroke: 0.5pt + black)
  content(P(5.6, 3.6), text(size: 10pt)[$(8\/3, 8\/3)$, $z = 400$], anchor: "west")
  line(P(5.5, 3.6), P(2.85, 2.75), stroke: 0.5pt + black)
  content(P(3.6, 6.4), text(fill: naranja, weight: "bold", size: 10pt)[$(2, 4)$, $z = 420$], anchor: "west")
  line(P(3.5, 6.3), P(2.12, 4.15), stroke: 0.5pt + naranja)
  content(P(0.2, 0.25), text(size: 10pt)[$z = 0$], anchor: "south-west")
  // leyenda
  circle(P(5.4, 9.3), radius: 0.09, fill: white, stroke: 1pt + naranja)
  content(P(5.8, 9.3), text(size: 10pt)[fuera de la región], anchor: "west")
  circle(P(5.4, 8.5), radius: 0.11, fill: naranja, stroke: none)
  content(P(5.8, 8.5), text(size: 10pt)[vértice óptimo], anchor: "west")
})
