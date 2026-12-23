// fig-b-03-02: manzanas: el pedido y las capacidades no tienen puntos en común; recorrido del simplex dual (lado B, cap. 3)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.55
#let sy = 0.42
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
  // las capacidades (rectángulo) y el pedido (sobre la recta x1 + x2 = 10): sin puntos en común
  rect(P(0, 0), P(3, 4), fill: claro.lighten(40%), stroke: none)
  line(P(10, 0), P(12, 0), P(12, 12), P(0, 12), P(0, 10), close: true, fill: region, stroke: none)
  ejes(14, 13, 1, 1, [$x_1$ [t del huerto/día]], [$x_2$ [t de Los Lirios/día]])
  // restricciones
  line(P(10, 0), P(0, 10), stroke: 1.2pt + azul)
  line(P(3, 0), P(3, 11.5), stroke: 1.2pt + naranja)
  line(P(0, 4), P(12, 4), stroke: 1.2pt + verde)
  rotulo((10, 0), (0, 10), 0.5, -0.55, text(fill: azul, size: 10pt)[pedido: $x_1 + x_2 = 10$])
  content(P(3, 11.5), text(fill: naranja, size: 10pt)[huerto: $x_1 = 3$], anchor: "west", padding: (left: 0.15))
  content(P(12, 4), text(fill: verde, size: 10pt)[Los Lirios:\ $x_2 = 4$], anchor: "south-east", padding: (bottom: 0.1))
  content(P(1.5, 2), text(fill: azul, size: 9pt)[cumple las\ capacidades], anchor: "center")
  content(P(10.5, 7.6), text(fill: naranja.darken(20%), size: 10pt)[cumple el pedido], anchor: "center")
  // recorrido del simplex dual
  paso((0, 0), (10, 0))
  paso((10, 0), (3, 7))
  hueco((0, 0), color: naranja); hueco((10, 0), color: naranja); hueco((3, 7), color: naranja)
  content(P(10, 0), text(size: 10pt)[$(10, 0)$\ $z = 3.000$], anchor: "south-west", padding: (left: 0.2, bottom: 0.15))
  content(P(5.3, 9.6), text(size: 10pt)[$(3, 7)$, $z = 3.700$:\ faltan 3 t de Los Lirios], anchor: "west")
  line(P(5.2, 9.4), P(3.12, 7.15), stroke: 0.5pt + black)
})
