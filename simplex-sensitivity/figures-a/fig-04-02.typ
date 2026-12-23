// fig-04-02: simplex dual-primal: fase 1 y fase 2 (cap. 4)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.3
#let sy = 0.18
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
// punto actual fuera de la región: anillo naranja grueso
#let actual(p) = cetz.draw.circle(P(..p), radius: 0.12, fill: white, stroke: 1.6pt + naranja)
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
  // región factible (sin la restricción de los tableros): (12, 0), (20, 0), (12, 16)
  line(P(12, 0), P(20, 0), P(12, 16), close: true, fill: region, stroke: none)
  ejes(28, 44, 4, 8, [$x_1$ [escritorios/semana]], [$x_2$ [estantes/semana]])
  // restricciones
  line(P(20, 0), P(0, 40), stroke: 1.2pt + azul)
  line(P(0, 25), P(28, 11), stroke: 1.2pt + naranja)
  line(P(12, 0), P(12, 42), stroke: 1.2pt + morado)
  rotulo((20, 0), (0, 40), 0.85, -0.3, text(fill: azul, size: 10pt)[corte: $2 x_1 + x_2 = 40$])
  rotulo((0, 25), (28, 11), 0.8, 0.3, text(fill: naranja, size: 10pt)[armado: $x_1 + 2 x_2 = 50$])
  content(P(12, 40), text(fill: morado, size: 10pt)[contrato: $x_1 = 12$], anchor: "west", padding: (left: 0.15))
  // recorrido: tramo fuera de la región (discontinuo) y tramo por los vértices (continuo)
  paso((0, 0), (12, 0), estilo: (paint: naranja, thickness: 1.8pt, dash: "dashed"))
  paso((12, 0), (20, 0))
  paso((20, 0), (12, 16))
  hueco((0, 0), color: naranja)
  vert((12, 0), color: naranja); vert((20, 0), color: naranja)
  circle(P(12, 16), radius: 0.11, fill: naranja, stroke: none)
  content(P(12, 0), text(size: 10pt)[$(12, 0)$\ $z = 480$], anchor: "south-east", padding: (right: 0.12, bottom: 0.45))
  content(P(20, 0), text(size: 10pt)[$(20, 0)$, $z = 800$], anchor: "south-west", padding: (left: 0.15, bottom: 0.12))
  content(P(12, 16), text(fill: naranja, weight: "bold")[$(12, 16)$, $z = 960$], anchor: "east", padding: (right: 0.25))
  // leyenda
  line(P(14.5, 34.4), P(17.5, 34.4), stroke: (paint: naranja, thickness: 1.8pt, dash: "dashed"))
  content(P(18.3, 34.4), text(size: 10pt)[fase 1 (simplex dual):\ fuera de la región], anchor: "west")
  line(P(14.5, 27.4), P(17.5, 27.4), stroke: (paint: naranja, thickness: 1.8pt))
  content(P(18.3, 27.4), text(size: 10pt)[fase 2 (simplex primal):\ por los vértices], anchor: "west")
})
