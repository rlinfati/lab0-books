// fig-b-01-01: galletas de avena y de chocolate: las soluciones básicas factibles y no factibles (lado B, cap. 1)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.5
#let sy = 0.6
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
  // región factible: (0, 0), (4, 0), (4, 3), (2, 6), (0, 7)
  line(P(0, 0), P(4, 0), P(4, 3), P(2, 6), P(0, 7), close: true, fill: region, stroke: none)
  ejes(16, 11, 2, 1, [$x_1$ [cientos de cajas de avena/día]], [$x_2$ [cientos de cajas de chocolate/día]])
  // restricciones
  line(P(14, 0), P(0, 7), stroke: 1.2pt + azul)
  line(P(6, 0), P(0, 9), stroke: 1.2pt + naranja)
  line(P(4, 0), P(4, 10.3), stroke: 1.2pt + verde)
  rotulo((14, 0), (0, 7), 0.25, 0.3, text(fill: azul, size: 10pt)[mezcladora: $h_1 = 0$])
  content(P(5.6, 1.5), text(fill: naranja, size: 10pt)[horno: $h_2 = 0$], anchor: "west")
  content(P(4, 10.3), text(fill: verde, size: 10pt)[avena: $h_3 = 0$], anchor: "west", padding: (left: 0.15))
  // soluciones básicas factibles (vértices)
  for p in ((0, 0), (4, 0), (4, 3), (2, 6), (0, 7)) { vert(p, color: azul) }
  content(P(4, 3), text(size: 10pt)[$(4, 3)$], anchor: "west", padding: (left: 0.15))
  content(P(2, 6), text(size: 10pt)[$(2, 6)$], anchor: "south-west", padding: (left: 0.12, bottom: 0.05))
  content(P(0, 7), text(size: 10pt)[$(0, 7)$], anchor: "south-west", padding: (left: 0.12, bottom: 0.08))
  content(P(4, 0), text(size: 10pt)[$(4, 0)$], anchor: "south-west", padding: (left: 0.12, bottom: 0.08))
  // soluciones básicas no factibles (cortes fuera de la región)
  for p in ((0, 9), (6, 0), (14, 0), (4, 5)) { hueco(p, color: gris) }
  content(P(0, 9), text(fill: gris, size: 10pt)[$(0, 9)$], anchor: "west", padding: (left: 0.15))
  content(P(4, 5), text(fill: gris, size: 10pt)[$(4, 5)$], anchor: "west", padding: (left: 0.15))
  content(P(6, 0), text(fill: gris, size: 10pt)[$(6, 0)$], anchor: "south-west", padding: (left: 0.1, bottom: 0.1))
  content(P(14, 0), text(fill: gris, size: 10pt)[$(14, 0)$], anchor: "south", padding: (bottom: 0.15))
  // leyenda
  circle(P(9, 9.2), radius: 0.075, fill: azul, stroke: none)
  content(P(9.5, 9.2), text(size: 10pt)[solución básica factible (vértice)], anchor: "west")
  circle(P(9, 8.2), radius: 0.09, fill: white, stroke: 1pt + gris)
  content(P(9.5, 8.2), text(size: 10pt)[solución básica no factible], anchor: "west")
})
