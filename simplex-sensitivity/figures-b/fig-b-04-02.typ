// fig-b-04-02: mesas y sillas: recorrido del simplex dual-primal (0,0) -> (4,0) -> (5/2,3) -> (7,3) (lado B, cap. 4)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.6
#let sy = 0.5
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
  // región factible: (5/2, 3), (7, 3), (0, 10), (0, 8)
  line(P(2.5, 3), P(7, 3), P(0, 10), P(0, 8), close: true, fill: region, stroke: none)
  ejes(11, 11.5, 1, 1, [$x_1$ [lotes de mesas/semana]], [$x_2$ [lotes de sillas/semana]])
  // restricciones
  line(P(10, 0), P(0, 10), stroke: 1.2pt + azul)
  line(P(4, 0), P(0, 8), stroke: 1.2pt + morado)
  line(P(0, 3), P(10.5, 3), stroke: 1.2pt + verde)
  rotulo((10, 0), (0, 10), 0.5, 0.3, text(fill: azul, size: 10pt)[barnizado])
  rotulo((4, 0), (0, 8), 0.56, -0.3, text(fill: morado, size: 10pt)[madera])
  content(P(10.5, 3), text(fill: verde, size: 10pt)[sillas: $x_2 = 3$], anchor: "south-east", padding: (bottom: 0.08))
  // recorrido: fase 1 (simplex dual), discontinua; fase 2 (simplex primal), continua
  paso((0, 0), (4, 0), estilo: (paint: naranja, thickness: 1.8pt, dash: "dashed"))
  paso((4, 0), (2.5, 3), estilo: (paint: naranja, thickness: 1.8pt, dash: "dashed"))
  paso((2.5, 3), (7, 3))
  hueco((0, 0), color: naranja); hueco((4, 0), color: naranja)
  vert((2.5, 3), color: naranja)
  circle(P(7, 3), radius: 0.11, fill: naranja, stroke: none)
  content(P(4, 0), text(size: 10pt)[$(4, 0)$, $z = 1.600$], anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
  content(P(4.4, 2.05), text(size: 10pt)[$(5\/2, 3)$\ $z = 1.900$], anchor: "west")
  line(P(4.3, 2.3), P(2.7, 2.9), stroke: 0.5pt)
  content(P(7, 3), text(fill: naranja, weight: "bold", size: 10pt)[$(7, 3)$, $z = 3.700$], anchor: "south-west", padding: (left: 0.15, bottom: 0.55))
  // leyenda
  line(P(5.5, 10.2), P(6.7, 10.2), stroke: (paint: naranja, thickness: 1.8pt, dash: "dashed"))
  content(P(7, 10.2), text(size: 10pt)[fase 1 (simplex dual)], anchor: "west")
  line(P(5.5, 9.2), P(6.7, 9.2), stroke: (paint: naranja, thickness: 1.8pt))
  content(P(7, 9.2), text(size: 10pt)[fase 2 (simplex primal)], anchor: "west")
})
