// fig-b-03-03: costo de electricidad por tramos de Collao Buses (lado B, cap. 3)
#import "/_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.11
#let sy = 0.00055
#let P(x, y) = (x * sx, y * sy)
#let num(v) = { let s = str(v).replace(".", ",").replace("-", "−"); if v >= 1000 { s.slice(0, s.len() - 3) + "." + s.slice(s.len() - 3) } else { s } }
#let ejes(x1, y1, dx, dy, xl, yl, x0: 0, y0: 0) = {
  import cetz.draw: *
  line(P(x0, 0), P(x1, 0), mark: (end: "stealth", fill: black), stroke: 0.7pt)
  line(P(0, y0), P(0, y1), mark: (end: "stealth", fill: black), stroke: 0.7pt)
  let x = x0
  while x <= x1 - dx / 2 { if x != 0 { line(P(x, 0), (rel: (0, -0.1))); content((rel: (0, -0.25)), text(9pt, num(x))) }; x += dx }
  let y = y0
  while y <= y1 - dy / 2 { if y != 0 { line(P(0, y), (rel: (-0.1, 0))); content((rel: (-0.08, 0)), text(9pt, num(y)), anchor: "east") }; y += dy }
  content((rel: (0, 0), to: P(0, 0)), text(9pt)[0], anchor: "north-east", padding: 0.08)
  content(P(x1, 0), xl, anchor: "north-east", padding: (top: 0.62, right: 0))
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


#set text(10pt)
#cetz.canvas({
  import cetz.draw: *
  ejes(85, 10500, 10, 1000, [consumo mensual [MWh]], [costo [M\$/mes]])
  line(P(0, 0), P(50, 5000), stroke: 1.6pt + azul)
  line(P(50, 5000), P(80, 9500), stroke: 1.6pt + azul)
  line(P(50, 0), P(50, 5000), stroke: (paint: gris, thickness: 0.6pt, dash: "dotted"))
  line(P(0, 5000), P(50, 5000), stroke: (paint: gris, thickness: 0.6pt, dash: "dotted"))
  rotulo((0, 0), (50, 5000), 0.5, 0.3, text(fill: azul)[pendiente 100 M\$/MWh])
  rotulo((50, 5000), (80, 9500), 0.5, 0.3, text(fill: azul)[pendiente 150 M\$/MWh])
  circle(P(50, 5000), radius: 0.09, fill: naranja, stroke: none)
  content(P(50, 5000), text(fill: naranja)[$(50, 5.000)$: punta,\ no diferenciable], anchor: "north-west", padding: (left: 0.25, top: 0.1))
  circle(P(80, 9500), radius: 0.06, fill: azul, stroke: none)
  content(P(80, 9500), [$(80, 9.500)$], anchor: "west", padding: 0.12)
  content(P(42, -2300), text(style: "italic")[convexa: la pendiente aumenta], anchor: "north")
})
