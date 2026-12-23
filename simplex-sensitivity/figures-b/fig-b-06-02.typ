// fig-b-06-02: dual de la mezcla de concentrados; y1 libre, óptimo (-20, 6) (lado B, cap. 6)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.04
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
  content(P(x1, 0), xl, anchor: "north-east", padding: (top: 0.45, right: 0))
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
  line(P(-120, 0), P(100, 0), P(-20, 6), P(-80, 8), P(-120, 9), P(-120, 0), close: true, fill: region, stroke: none)
  ejes(150, 11, 20, 1, [$y_1$ [MM\$/cien t]], [$y_2$ [MM\$/t de cobre]], x0: -140)
  line(P(100, 0), P(-100, 10), stroke: 1.2pt + azul)
  line(P(145, 0.5), P(-140, 10), stroke: 1.2pt + naranja)
  line(P(145, 2.375), P(-130, 9.25), stroke: 1.2pt + verde)
  rotulo((100, 0), (-100, 10), 0.12, 0.3, text(fill: azul, size: 10pt)[A: $y_1 + 20 y_2 = 100$])
  rotulo((145, 0.5), (-140, 10), 0.35, 0.3, text(fill: naranja, size: 10pt)[B: $y_1 + 30 y_2 = 160$])
  rotulo((145, 2.375), (-130, 9.25), 0.3, 0.3, text(fill: verde, size: 10pt)[C: $y_1 + 40 y_2 = 240$])
  // isoobjetivo por el óptimo: 10 y1 + 280 y2 = 1480
  line(P(-120, 9.5), P(100, 1.643), stroke: iso)
  vert((100, 0)); vert((-80, 8))
  content(P(100, 0), text(10pt)[$(100, 0)$, $w = 1.000$], anchor: "south-west", padding: (left: 0.3, bottom: 0.3))
  content(P(-80, 8), text(10pt)[$(-80, 8)$, $w = 1.440$], anchor: "north-east", padding: (right: 0.1, top: 0.1))
  circle(P(-20, 6), radius: 0.11, fill: naranja, stroke: none)
  content(P(-20, 6), text(10pt, fill: naranja, weight: "bold")[óptimo $(-20, 6)$, $w = 1.480$], anchor: "north-east", padding: (right: 0.15, top: 0.15))
  content(P(-60, 2), text(fill: naranja.darken(20%), size: 10pt)[región factible del dual\ (sigue hacia la izquierda)], anchor: "center")
})
