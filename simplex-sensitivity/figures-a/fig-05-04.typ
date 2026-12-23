// fig-05-04: recorrido del escalamiento afín por el interior de la región, desde (5, 5) hacia (10, 20) (cap. 5)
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
#let sale = 2.8pt   // grosor de la recta de la variable que sale
// punto final del recorrido
#let actual(p) = cetz.draw.circle(P(..p), radius: 0.12, fill: naranja, stroke: none)
// iterados x^0, ..., x^9 del escalamiento afín (fracción de paso 0,9), calculados aparte
#let pts = (
  (5.0, 5.0), (13.1803, 11.1394), (10.0749, 19.2355), (10.0309, 19.8768), (9.9925, 19.9930),
  (10.0032, 19.9914), (9.9995, 19.9995), (10.0002, 19.9994), (10.0000, 20.0000), (10.0000, 20.0000),
)
#let paso(a, b) = cetz.draw.line(P(..a), P(..b), stroke: camino, mark: (end: "stealth", fill: naranja, scale: 1.1))

#cetz.canvas({
  import cetz.draw: *
  // marco invisible: mismo tamaño que las figuras del caso
  rect((-1.0, -1.25), (10.3, 8.4), stroke: none)
  // región factible
  line(P(0, 0), P(20, 0), P(10, 20), P(0, 25), close: true, fill: region, stroke: none)
  ejes(30, 45, 5, 5, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // restricciones
  line(P(20, 0), P(0, 40), stroke: 1.2pt + azul)
  line(P(30, 10), P(0, 25), stroke: 1.2pt + naranja)
  line(P(80 / 3, 0), P(0, 40), stroke: 1.2pt + verde)
  rotulo((20, 0), (0, 40), 0.17, -0.4, text(fill: azul)[corte: $h_1 = 0$])
  rotulo((0, 25), (30, 10), 0.8, 0.34, text(fill: naranja)[armado: $h_2 = 0$])
  rotulo((80 / 3, 0), (0, 40), 0.55, 0.32, text(fill: verde)[tableros: $h_3 = 0$])
  // isoutilidad por el óptimo
  line(P(25, 0), P(0, 100 / 3), stroke: iso)
  rotulo((25, 0), (0, 100 / 3), 0.15, -0.3, text(fill: gris, size: 10pt)[$z = 1.000$])
  // vértices
  vert((0, 0)); vert((20, 0)); vert((0, 25)); vert((10, 20))
  // recorrido interior: las dos primeras flechas se ven; las demás quedan dentro del punto final
  paso(pts.at(0), pts.at(1))
  paso(pts.at(1), pts.at(2))
  for i in range(2, pts.len() - 1) { line(P(..pts.at(i)), P(..pts.at(i + 1)), stroke: camino) }
  for i in range(0, 3) { circle(P(..pts.at(i)), radius: 0.07, fill: naranja, stroke: none) }
  actual((10, 20))
  content((rel: (0.12, -0.05), to: P(..pts.at(0))), text(fill: naranja)[$x^0 = (5, 5)$], anchor: "west")
  content((rel: (0.15, 0), to: P(..pts.at(1))), text(fill: naranja)[$x^1$], anchor: "west")
  content((rel: (-0.2, -0.25), to: P(..pts.at(2))), text(fill: naranja)[$x^2$], anchor: "east")
  content(P(1.5, 15), text(fill: naranja)[óptimo $(10, 20)$\ $z = 1.000$], anchor: "north-west")
})
