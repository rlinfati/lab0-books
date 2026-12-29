// fig-b-04-01: restricciones redundantes del ejercicio de trigo y maíz (lado B, cap. 4)
#import "/_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.075
#let sy = 0.07
#let P(x, y) = (x * sx, y * sy)
#let num(v) = { let s = str(v).replace(".", ",").replace("-", "−"); if v >= 1000 { s.slice(0, s.len() - 3) + "." + s.slice(s.len() - 3) } else { s } }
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
#let red = (paint: gris, thickness: 1pt, dash: "dashed")

#set text(10pt)
#cetz.canvas({
  import cetz.draw: *
  line(P(0, 0), P(100, 0), P(60, 40), P(0, 70), close: true, fill: region, stroke: none)
  ejes(145, 112, 20, 20, [$x_1$ [ha de trigo]], [$x_2$ [ha de maíz]])
  line(P(100, 0), P(0, 100), stroke: 1.2pt + azul)
  line(P(140, 0), P(0, 70), stroke: 1.2pt + verde)
  line(P(0, 80), P(140, 80), stroke: red)
  line(P(400 / 3, 0), P(60, 110), stroke: red)
  line(P(124, 0), P(0, 77.5), stroke: iso)
  rotulo((100, 0), (0, 100), 0.85, 0.3, text(fill: azul)[tierra: $x_1 + x_2 = 100$])
  rotulo((140, 0), (0, 70), 0.33, 0.4, text(fill: verde)[agua: $4 x_1 + 8 x_2 = 560$])
  content(P(140, 80), text(fill: gris)[semilla: $x_2 = 80$ (redundante)], anchor: "south-east", padding: 0.08)
  rotulo((400 / 3, 0), (60, 110), 0.42, 0.6, text(fill: gris)[maquinaria: $3 x_1 + 2 x_2 = 400$\ (redundante)])
  rotulo((124, 0), (0, 77.5), 0.14, -0.3, text(fill: naranja, size: 9pt)[$z = 62.000$])
  // vértices
  vert((0, 0)); vert((100, 0)); vert((0, 70))
  content(P(0, 0), [$(0, 0)$, $z = 0$], anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
  content(P(84, 1), [$(100, 0)$\ $z = 50.000$], anchor: "south-east")
  content(P(0, 57), [$(0, 70)$\ $z = 56.000$], anchor: "north-west", padding: (left: 0.15))
  circle(P(60, 40), radius: 0.11, fill: naranja, stroke: none)
  content(P(60, 40), text(fill: naranja, )[óptimo $(60, 40)$\ $z = 62.000$ M\$], anchor: "north-east", padding: (right: 0.25, top: 0.1))
})
