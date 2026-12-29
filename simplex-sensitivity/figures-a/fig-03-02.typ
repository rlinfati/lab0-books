// fig-03-02: recorrido del simplex dual en la compra de tableros (cap. 3)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.5
#let sy = 0.3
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
// punto actual fuera de la región: anillo naranja grueso
#let actual(p) = cetz.draw.circle(P(..p), radius: 0.12, fill: white, stroke: 1.6pt + naranja)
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
  // región factible: (3, 12), (4, 8), (8, 0), (15, 0)
  line(P(3, 12), P(4, 8), P(8, 0), P(15, 0), close: true, fill: region, stroke: none)
  ejes(17, 26, 2, 4, [$x_1$ [cargas de Los Lirios/semana]], [$x_2$ [cargas de Nonguén/semana]])
  // restricciones
  line(P(6, 0), P(0, 24), stroke: 1.2pt + azul)
  line(P(8, 0), P(0, 16), stroke: 1.2pt + naranja)
  line(P(15, 0), P(0, 15), stroke: 1.2pt + verde)
  rotulo((6, 0), (0, 24), 0.8, 0.3, text(fill: azul, size: 10pt)[primera: $4 x_1 + x_2 = 24$])
  rotulo((8, 0), (0, 16), 0.69, -0.45, text(fill: naranja, size: 10pt, align(center)[segunda:\ $2 x_1 + x_2 = 16$]))
  rotulo((15, 0), (0, 15), 0.2, 0.3, text(fill: verde, size: 10pt)[patio: $x_1 + x_2 = 15$])
  // recorrido del simplex dual
  paso((0, 0), (6, 0))
  paso((6, 0), (4, 8))
  hueco((0, 0), color: naranja); hueco((6, 0), color: naranja)
  circle(P(4, 8), radius: 0.11, fill: naranja, stroke: none)
  content(P(0.3, 4.2), text(size: 10pt)[$(0, 0)$\ $z = 0$], anchor: "south-west")
  content(P(5.4, 0.7), text(size: 10pt)[$(6, 0)$\ $z = 4.200$], anchor: "south-east")
  content(P(9, 11.2), text(fill: naranja, weight: "bold")[$(4, 8)$, $z = 5.200$], anchor: "west")
  line(P(8.9, 11), P(4.4, 8.25), stroke: 0.6pt + naranja)
  // leyenda
  circle(P(10, 23), radius: 0.09, fill: white, stroke: 1pt + naranja)
  content(P(10.6, 23), text(size: 10pt)[fuera de la región], anchor: "west")
  circle(P(10, 20.6), radius: 0.09, fill: naranja, stroke: none)
  content(P(10.6, 20.6), text(size: 10pt)[vértice de la región], anchor: "west")
})
