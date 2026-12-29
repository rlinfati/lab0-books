// fig-b-08-01: buses eléctricos; relajación, puntos enteros, corte 2 x1 + x2 <= 7 y óptimo entero (2, 3) (lado B, cap. 8)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 1.3
#let sy = 1.0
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
// número de iteración en un círculo
#let paso(p, n) = {
  cetz.draw.circle(P(..p), radius: 0.2, fill: white, stroke: 0.8pt + naranja)
  cetz.draw.content(P(..p), text(9pt, fill: naranja, weight: "bold", str(n)))
}

#cetz.canvas({
  import cetz.draw: *
  line(P(0, 0), P(3, 0), P(3, 4 / 3), P(2, 3), P(0, 5), close: true, fill: region, stroke: none)
  ejes(5.3, 7.3, 1, 1, [$x_1$ [buses articulados]], [$x_2$ [buses estándar]])
  line(P(3.8, 0), P(0, 19 / 3), stroke: 1.2pt + azul)
  line(P(5, 0), P(0, 5), stroke: 1.2pt + naranja)
  line(P(3, 0), P(3, 6.8), stroke: 1.2pt + verde)
  line(P(3.5, 0), P(0.15, 6.7), stroke: (paint: morado, thickness: 1.4pt, dash: "dashed"))
  content(P(3, 6.8), text(fill: verde, size: 10pt)[andenes: $x_1 = 3$], anchor: "south", padding: (bottom: 0.08))
  content(P(3.3, 6.3), text(10pt)[#text(fill: azul)[presupuesto: $5 x_1 + 3 x_2 = 19$]\ #text(fill: naranja)[cargadores: $x_1 + x_2 = 5$]\ #text(fill: morado)[corte: $2 x_1 + x_2 = 7$]], anchor: "north-west")
  // planes enteros factibles
  for i in range(0, 4) {
    for j in range(0, 6) {
      if 5 * i + 3 * j <= 19 and i + j <= 5 { circle(P(i, j), radius: 0.07, fill: azul, stroke: none) }
    }
  }
  // isoutilidad por el óptimo entero: 160 x1 + 90 x2 = 590
  line(P(0.4, 5.84), P(3.6, 0.15), stroke: iso)
  // óptimo de la relajación (fuera de los enteros) y óptimo entero
  circle(P(3, 4 / 3), radius: 0.1, fill: white, stroke: 1.2pt + naranja)
  content(P(3.7, 2.3), text(10pt)[relajación: $(3, 4 slash 3)$, $z = 600$], anchor: "west")
  line(P(3.68, 2.2), P(3.08, 1.42), stroke: 0.5pt)
  circle(P(2, 3), radius: 0.12, fill: naranja, stroke: none)
  content(P(2, 3), text(10pt, fill: naranja, weight: "bold")[óptimo entero $(2, 3)$, $z = 590$], anchor: "south-west", padding: (left: 0.25, bottom: 0.1))
  content(P(3.9, 0.75), box(fill: white, inset: 1.5pt, text(10pt)[redondeo: $(3, 1)$, $z = 570$]), anchor: "west")
  line(P(3.88, 1.0), P(3.1, 1.0), stroke: 0.5pt)
})
