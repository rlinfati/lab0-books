// fig-04-08: modelo infactible de veladores y camarotes (cap. 4)
#import "/_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.27
#let sy = 0.25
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


#set text(10pt)
#cetz.canvas({
  import cetz.draw: *
  // primer cuadrante
  rect(P(0, 0), P(35, 28), fill: none, stroke: (paint: azul, thickness: 0.8pt, dash: "dashed"))
  // semiplanos
  line(P(-5, -8), P(35, -8), P(35, -7.5), P(-5, 12.5), close: true, fill: azul.transparentize(85%), stroke: none)
  line(P(-3, 28), P(35, 28), P(35, -8), P(33, -8), close: true, fill: verde.transparentize(84%), stroke: none)
  ejes(35, 28, 5, 4, [$x_1$ [veladores/semana]], [$x_2$ [camarotes/semana]], x0: -5, y0: -8)
  content(P(34.5, 27.5), text(fill: azul)[primer cuadrante: $x_1, x_2 >= 0$], anchor: "north-east")
  line(P(-5, 12.5), P(35, -7.5), stroke: 1.3pt + azul)
  line(P(-3, 28), P(33, -8), stroke: 1.3pt + verde)
  rotulo((-5, 12.5), (35, -7.5), 0.27, 0.35, text(fill: azul)[taller: $2 x_1 + 4 x_2 = 40$])
  rotulo((-3, 28), (33, -8), 0.2, 0.35, text(fill: verde)[pedido: $x_1 + x_2 = 25$])
  content(P(2, 2), text(fill: azul)[$2 x_1 + 4 x_2 <= 40$], anchor: "south-west")
  content(P(22, 14), text(fill: verde)[$x_1 + x_2 >= 25$], anchor: "south-west")
  content(P(1, 14.5), text(style: "italic")[ningún punto\ cumple ambas], anchor: "west")
  // cortes con los ejes
  for p in ((20, 0), (0, 10), (25, 0), (0, 25)) { vert(p) }
  // intersección fuera del primer cuadrante
  circle(P(30, -5), radius: 0.1, fill: naranja, stroke: none)
  content(P(18.5, -5.6), box(fill: white, inset: 2pt, text(fill: naranja)[$(30, -5)$: se cruzan aquí,\ pero $x_2 < 0$]), anchor: "east")
  line(P(18.6, -5.6), P(29.4, -5.05), stroke: 0.5pt + naranja)
})
