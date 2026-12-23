// fig-04-04: región factible de los jugos, recta por el origen (cap. 4)
#import "/_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.8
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


#cetz.canvas({
  import cetz.draw: *
  line(P(0, 0), P(4, 4), P(2, 8), P(0, 10), close: true, fill: region, stroke: none)
  ejes(12, 13, 1, 1, [$x_1$ [miles de litros de frambuesa/día]], [$x_2$ [miles de litros de manzana/día]])
  line(P(6, 0), P(0, 12), stroke: 1.2pt + azul)
  line(P(10, 0), P(0, 10), stroke: 1.2pt + verde)
  line(P(0, 0), P(11.5, 11.5), stroke: 2pt + morado)
  content(P(0.3, 12), text(fill: azul)[pasteurización: $2 x_1 + x_2 = 12$], anchor: "west")
  rotulo((10, 0), (0, 10), 0.17, 0.3, text(fill: verde, size: 10pt)[envasado: $x_1 + x_2 = 10$])
  rotulo((0, 0), (11.5, 11.5), 0.8, -0.32, text(fill: morado, size: 10pt)[acuerdo: $x_1 = x_2$])
  // vértices
  vert((0, 0)); vert((2, 8)); vert((0, 10))
  content(P(0, 0), [$(0, 0)$, $z = 0$], anchor: "south-west", padding: (left: 0.4, bottom: 0.1))
  content(P(2, 8), [$(2, 8)$, $z = 300$], anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
  content(P(2.5, 10), anchor: "west", [$(0, 10)$, $z = 200$])
  // punto de prueba de la restricción del acuerdo
  circle(P(0, 1), radius: 0.11, fill: white, stroke: 1.2pt + morado)
  content(P(4.4, 11), text(fill: morado, size: 9.5pt)[prueba del acuerdo: $(0, 1)$ ✓], anchor: "west")
  line(P(4.3, 10.85), P(0.2, 1.2), stroke: (paint: morado, thickness: 0.5pt), mark: (end: "stealth", fill: morado))
  line(P(2.45, 10), P(0.2, 10), stroke: 0.6pt, mark: (end: "stealth", fill: black))
  circle(P(4, 4), radius: 0.11, fill: naranja, stroke: none)
  content(P(3.75, 4.1), text(fill: naranja, weight: "bold")[$(4, 4)$, $z = 360$], anchor: "south-east")
  // vértice perdido
  circle(P(6, 0), radius: 0.09, fill: white, stroke: 1pt + azul)
  content(P(6.2, 0.2), text(9.5pt)[$(6, 0)$\ sin el acuerdo], anchor: "south-west")
})
