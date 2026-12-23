// fig-b-04-01: avellanos y frutillas: recorrido de la M grande y de las dos fases (0,0) -> (0,6) -> (6,4) (lado B, cap. 4)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.42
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
  // región factible: (0, 6), (6, 4), (0, 10)
  line(P(0, 6), P(6, 4), P(0, 10), close: true, fill: region, stroke: none)
  ejes(19, 11.5, 2, 1, [$x_1$ [ha de avellano]], [$x_2$ [ha de frutillas]])
  // restricciones
  line(P(10, 0), P(0, 10), stroke: 1.2pt + azul)
  line(P(18, 0), P(0, 6), stroke: 1.2pt + morado)
  content(P(0.6, 10.7), text(fill: azul, size: 10pt)[tierra: $x_1 + x_2 = 10$], anchor: "west")
  rotulo((18, 0), (0, 6), 0.3, 0.3, text(fill: morado, size: 10pt)[empleo: $x_1 + 3 x_2 = 18$])
  // isoutilidad por el óptimo: 5 x1 + 3 x2 = 42
  line(P(8.4, 0), P(2.4, 10), stroke: iso)
  // recorrido: tramo fuera de la región (artificial positiva) y tramo por el borde
  paso((0, 0), (0, 6), estilo: (paint: naranja, thickness: 1.8pt, dash: "dashed"))
  paso((0, 6), (6, 4))
  hueco((0, 0), color: naranja)
  vert((0, 6), color: naranja)
  circle(P(6, 4), radius: 0.11, fill: naranja, stroke: none)
  vert((0, 10))
  content(P(0, 6), text(size: 10pt)[$(0, 6)$, $z = 18$], anchor: "south-west", padding: (left: 0.25, bottom: 0.15))
  content(P(6, 4), text(fill: naranja, weight: "bold", size: 10pt)[$(6, 4)$, $z = 42$], anchor: "south-west", padding: (left: 0.2, bottom: 0.1))
  content(P(0, 0), text(size: 10pt)[$a_2 = 18$], anchor: "south-west", padding: (left: 0.25, bottom: 0.15))
  // leyenda
  line(P(11, 10.2), P(13, 10.2), stroke: (paint: naranja, thickness: 1.8pt, dash: "dashed"))
  content(P(13.4, 10.2), text(size: 10pt)[con $a_2 > 0$: fuera de la región], anchor: "west")
  line(P(11, 9), P(13, 9), stroke: (paint: naranja, thickness: 1.8pt))
  content(P(13.4, 9), text(size: 10pt)[por el borde de la región], anchor: "west")
})
