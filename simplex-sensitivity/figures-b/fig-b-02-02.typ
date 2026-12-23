// fig-b-02-02: ahumados con 8 h de envasado: óptimos múltiples en el lado (5,2)-(4,4) (lado B, cap. 2)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.62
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
  // región factible: (0, 0), (5, 0), (5, 2), (4, 4), (0, 8)
  line(P(0, 0), P(5, 0), P(5, 2), P(4, 4), P(0, 8), close: true, fill: region, stroke: none)
  ejes(12, 13, 1, 2, [$x_1$ [cientos de kg de salmón/día]], [$x_2$ [cientos de kg de trucha/día]])
  // restricciones
  line(P(6, 0), P(0, 12), stroke: 1.2pt + azul)
  line(P(8, 0), P(0, 8), stroke: 1.2pt + naranja)
  line(P(5, 0), P(5, 10), stroke: 1.2pt + verde)
  rotulo((6, 0), (0, 12), 0.8, 0.3, text(fill: azul, size: 10pt)[horno = isoutilidad])
  rotulo((8, 0), (0, 8), 0.7, -0.3, text(fill: naranja, size: 10pt)[envasado])
  content(P(5, 10), text(fill: verde, size: 10pt)[salmón: $x_1 = 5$], anchor: "west", padding: (left: 0.15))
  // lado óptimo
  line(P(5, 2), P(4, 4), stroke: (paint: naranja, thickness: 4pt, cap: "round"))
  // recorrido
  paso((0, 0), (5, 0))
  paso((5, 0), (5, 2))
  vert((0, 0), color: naranja); vert((5, 0), color: naranja)
  circle(P(5, 2), radius: 0.11, fill: naranja, stroke: none)
  circle(P(4, 4), radius: 0.11, fill: naranja, stroke: none)
  vert((0, 8))
  content(P(7.4, 7.2), text(size: 10pt)[$(4, 4)$, $z = 3.600$ (si entra $h_3$)], anchor: "west")
  line(P(7.3, 7.2), P(4.15, 4.15), stroke: 0.5pt + black)
  content(P(7.4, 4.6), text(size: 10pt)[$(5, 2)$, $z = 3.600$], anchor: "west")
  line(P(7.3, 4.6), P(5.15, 2.15), stroke: 0.5pt + black)
  content(P(8.6, 1.8), text(size: 10pt)[$(5, 0)$, $z = 3.000$], anchor: "west")
  line(P(8.5, 1.8), P(5.15, 0.1), stroke: 0.5pt + black)
  content(P(7.4, 10.8), text(fill: naranja, size: 10pt)[lado óptimo: de $(5, 2)$ a $(4, 4)$], anchor: "west")
})
