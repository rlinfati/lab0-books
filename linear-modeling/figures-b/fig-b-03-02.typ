// fig-b-03-02: puntos enteros del ejercicio de closets y cocinas (lado B, cap. 3)
#import "/_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 1.6
#let sy = 1.2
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


#let iso = (paint: naranja, thickness: 1pt, dash: "dashed")

#set text(10pt)
#cetz.canvas({
  import cetz.draw: *
  line(P(0, 0), P(10 / 3, 0), P(2.5, 2.5), P(0, 4), close: true, fill: region.lighten(40%), stroke: none)
  ejes(5.3, 5.5, 1, 1, [$x_1$ [closets/día]], [$x_2$ [cocinas/día]])
  line(P(10 / 3, 0), P(1.9, 4.3), stroke: 1.2pt + azul)
  line(P(5.3, 0.82), P(0, 4), stroke: 1.2pt + verde)
  content(P(1.95, 4.3), text(fill: azul)[CNC: $3 x_1 + x_2 = 10$], anchor: "west", padding: (left: 0.1))
  rotulo((5.3, 0.82), (0, 4), 0.2, 0.3, text(fill: verde)[armado: $3 x_1 + 5 x_2 = 20$])
  // isoutilidad z = 2.000 (400 x1 + 500 x2)
  line(P(5, 0), P(0, 4), stroke: iso)
  rotulo((5, 0), (0, 4), 0.14, -0.3, text(fill: naranja)[$z = 2.000$])
  // puntos enteros factibles
  for a in range(0, 4) {
    for b in range(0, 5) {
      if 3 * a + b <= 10 and 3 * a + 5 * b <= 20 { circle(P(a, b), radius: 0.06, fill: black, stroke: none) }
    }
  }
  // relajación lineal
  content(P(2.5, 2.5), text(13pt, fill: azul)[☆], anchor: "center")
  content(P(2.68, 2.55), text(fill: azul)[relajación $(2","5; 2","5)$, $z = 2.250$], anchor: "south-west")
  // redondeo hacia arriba (infactible)
  let rojo = rgb("#C0392B")
  line(P(2.93, 2.91), P(3.07, 3.09), stroke: 1.6pt + rojo)
  line(P(2.93, 3.09), P(3.07, 2.91), stroke: 1.6pt + rojo)
  content(P(3, 3.1), text(fill: rojo)[redondeo $(3, 3)$: infactible], anchor: "south-west", padding: (left: 0.1))
  // redondeo hacia abajo
  circle(P(2, 2), radius: 0.12, fill: none, stroke: 1pt + black)
  content(P(2, 2), [$(2, 2)$, $z = 1.800$], anchor: "north-east", padding: 0.12)
  // óptimo entero
  circle(P(0, 4), radius: 0.13, fill: naranja, stroke: none)
  content(P(0.1, 4.6), text(fill: naranja)[óptimo entero $(0, 4)$, $z = 2.000$], anchor: "south-west")
})
