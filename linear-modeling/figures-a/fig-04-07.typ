// fig-04-07: región no acotada de las empanadas (cap. 4)
#import "/_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.13
#let sy = 0.13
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
  // región no acotada (recortada al cuadro), desvanecida hacia arriba y a la derecha
  line(P(0, 30), P(20, 10), P(70, 35), P(70, 70), P(0, 70), close: true, stroke: none,
    fill: gradient.linear(region, region, region.lighten(70%), angle: -45deg))
  ejes(72, 72, 10, 10, [$x_1$ [docenas de pino/día]], [$x_2$ [docenas de queso/día]])
  line(P(30, 0), P(0, 30), stroke: 1.2pt + azul)
  line(P(0, 0), P(70, 35), stroke: 1.2pt + verde)
  line(P(60, 0), P(0, 60), stroke: (paint: gris, thickness: 1pt, dash: "dotted"))
  rotulo((30, 0), (0, 30), 0.5, -0.35, text(fill: azul)[contrato: $x_1 + x_2 = 30$])
  rotulo((0, 0), (70, 35), 0.43, 0.45, text(fill: verde)[variedad:\ $x_1 = 2 x_2$])
  rotulo((60, 0), (0, 60), 0.15, -0.35, text(fill: gris)[horno: $x_1 + x_2 = 60$])
  // isoutilidades 5 x1 + 4 x2 = k
  line(P(28, 0), P(0, 35), stroke: iso)
  line(P(56, 0), P(0, 70), stroke: iso)
  line(P(70, 12.5), P(24, 70), stroke: iso)
  content(P(0, 35), text(fill: naranja)[$z = 140$], anchor: "west", padding: (left: 0.15))
  content(P(0, 70), text(fill: naranja)[$z = 280$], anchor: "north-west", padding: (left: 0.15))
  content(P(24, 70), text(fill: naranja)[$z = 400$], anchor: "south", padding: 0.08)
  // dirección de mejora (5, 4)
  line(P(36, 46), P(51, 58), mark: (end: "stealth", fill: naranja, scale: 1.4), stroke: 1.6pt + naranja)
  content(P(51, 58), text(fill: naranja, weight: "bold")[$z$ crece sin límite], anchor: "south-west", padding: 0.08)
  // vértices y puntos de la recta de variedad
  vert((0, 30)); vert((20, 10))
  content(P(0, 30), [$(0, 30)$, $z = 120$], anchor: "south-west", padding: (left: 0.15, bottom: 0.1))
  content(P(20, 10), [$(20, 10)$, $z = 140$], anchor: "north-west", padding: (left: 0.2, top: 0.05))
  circle(P(60, 30), radius: 0.06, fill: verde, stroke: none)
  content(P(60, 30), text(fill: verde)[$(60, 30)$], anchor: "north-west", padding: 0.1)
})
