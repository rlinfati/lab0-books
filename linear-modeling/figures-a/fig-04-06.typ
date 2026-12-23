// fig-04-06: óptimos múltiples en el ejemplo del yogur (cap. 4)
#import "/_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.75
#let sy = 0.7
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


#let iso = (paint: naranja, thickness: 1pt, dash: "dashed")

#set text(10pt)
#cetz.canvas({
  import cetz.draw: *
  line(P(0, 0), P(10, 0), P(6, 4), P(2, 6), P(0, 6), close: true, fill: region, stroke: none)
  ejes(15, 11, 1, 1, [$x_1$ [lotes de natural/día]], [$x_2$ [lotes con frutas/día]])
  line(P(10, 0), P(0, 10), stroke: 1.2pt + azul)
  line(P(14, 0), P(0, 7), stroke: 1.2pt + verde)
  line(P(0, 6), P(15, 6), stroke: 1.2pt + morado)
  rotulo((10, 0), (0, 10), 0.8, 0.55, text(fill: azul)[leche: $x_1 + x_2 = 10$])
  rotulo((14, 0), (0, 7), 0.16, 0.8, text(fill: verde)[envasado: $x_1 + 2 x_2 = 14$\ #text(fill: naranja)[(isoutilidad $z = 2.800$)]])
  content(P(15, 6), text(fill: morado)[fruta: $x_2 = 6$], anchor: "south-east", padding: 0.08)
  // isoutilidades 200 x1 + 400 x2 = k
  line(P(8, 0), P(0, 4), stroke: iso)
  line(P(14, 0), P(0, 7), stroke: iso)
  rotulo((8, 0), (0, 4), 0.55, 0.25, text(fill: naranja)[$z = 1.600$])
  // lado CD: óptimos múltiples
  line(P(6, 4), P(2, 6), stroke: 3pt + naranja)
  content(P(7.4, 6.6), text(fill: naranja, weight: "bold")[todos los puntos del lado CD\ son óptimos], anchor: "south-west")
  line(P(7.3, 6.9), P(5.2, 4.9), stroke: (paint: naranja, thickness: 0.5pt), mark: (end: ">", fill: naranja))
  // vértices
  vert((0, 0)); vert((10, 0)); vert((0, 6))
  content(P(0, 0), [$z = 0$], anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
  content(P(9.2, 0.12), box(fill: region, inset: 2pt)[$(10, 0)$, $z = 2.000$], anchor: "south-east")
  content(P(0.15, 5.85), [$(0, 6)$\ $z = 2.400$], anchor: "north-west")
  circle(P(6, 4), radius: 0.11, fill: naranja, stroke: none)
  circle(P(2, 6), radius: 0.11, fill: naranja, stroke: none)
  content(P(6.4, 4.0), text(fill: naranja)[C $(6, 4)$, $z = 2.800$], anchor: "west")
  content(P(6.6, 9.3), text(fill: naranja)[D $(2, 6)$, $z = 2.800$], anchor: "west")
  line(P(6.5, 9.2), P(2.15, 6.2), stroke: 0.6pt + naranja, mark: (end: "stealth", fill: naranja))
  circle(P(4, 5), radius: 0.07, fill: white, stroke: 1pt + naranja)
  content(P(4.15, 5.15), text(9pt)[$(4, 5)$], anchor: "south-west")
})
