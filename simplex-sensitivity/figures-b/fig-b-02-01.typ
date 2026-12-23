// fig-b-02-01: pan de molde: recorrido del simplex primal (0,0) -> (4,0) -> (4,3) -> (3,6) (lado B, cap. 2)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.75
#let sy = 0.42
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
  // región factible: (0, 0), (4, 0), (4, 3), (3, 6), (0, 9)
  line(P(0, 0), P(4, 0), P(4, 3), P(3, 6), P(0, 9), close: true, fill: region, stroke: none)
  ejes(11, 16, 1, 2, [$x_1$ [miles de panes integrales/día]], [$x_2$ [miles de panes blancos/día]])
  // restricciones
  line(P(4, 0), P(4, 15), stroke: 1.2pt + azul)
  line(P(5, 0), P(0, 15), stroke: 1.2pt + naranja)
  line(P(9, 0), P(0, 9), stroke: 1.2pt + verde)
  content(P(4, 15), text(fill: azul, size: 10pt)[harina: $x_1 = 4$], anchor: "west", padding: (left: 0.15))
  rotulo((5, 0), (0, 15), 0.82, -0.3, text(fill: naranja, size: 10pt)[horno])
  rotulo((9, 0), (0, 9), 0.12, 0.3, text(fill: verde, size: 10pt)[rebanadora])
  // isoutilidad por el óptimo: 300 x1 + 200 x2 = 2.100
  line(P(7, 0), P(0, 10.5), stroke: iso)
  // recorrido del simplex primal
  paso((0, 0), (4, 0))
  paso((4, 0), (4, 3))
  paso((4, 3), (3, 6))
  vert((0, 0), color: naranja); vert((4, 0), color: naranja); vert((4, 3), color: naranja)
  circle(P(3, 6), radius: 0.11, fill: naranja, stroke: none)
  vert((0, 9))
  content(P(2, 0), text(size: 9pt)[1], anchor: "south", padding: (bottom: 0.15))
  content(P(4, 1.5), text(size: 9pt)[2], anchor: "east", padding: (right: 0.15))
  content(P(3.5, 4.5), text(size: 9pt)[3], anchor: "east", padding: (right: 0.15))
  // rótulos de los puntos, con líneas guía
  content(P(7.2, 6), text(size: 10pt)[$(4, 3)$, $z = 1.800$], anchor: "west")
  line(P(7.1, 6), P(4.15, 3.1), stroke: 0.5pt + black)
  content(P(7.2, 3.6), text(size: 10pt)[$(4, 0)$, $z = 1.200$], anchor: "west")
  line(P(7.1, 3.6), P(4.15, 0.15), stroke: 0.5pt + black)
  content(P(5.2, 9), text(fill: naranja, weight: "bold", size: 10pt)[$(3, 6)$, $z = 2.100$], anchor: "west")
  line(P(5.1, 9), P(3.15, 6.2), stroke: 0.5pt + naranja)
  content(P(7.2, 12), text(fill: gris, size: 9pt)[isoutilidad\ $z = 2.100$], anchor: "west")
  line(P(7.1, 12), P(1.2, 8.7), stroke: 0.5pt + gris)
})
