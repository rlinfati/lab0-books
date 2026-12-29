// fig-07-02: utilidad óptima en función de las horas de corte (análisis paramétrico, cap. 7)
#import "../_typst/common/figure-style.typ": *
#show: figura

// --- ejes propios (coordenadas del modelo -> cm) ---
#let sx = 0.13
#let sy = 0.0055
#let P(x, y) = (x * sx, y * sy)
#let num(v) = { let s = str(v).replace(".", ","); if v >= 1000 { s.slice(0, s.len() - 3) + "." + s.slice(s.len() - 3) } else { s } }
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

// z*(b1): 30 b1 hasta 25 h; 750 + 50/3 (b1 - 25) hasta 47,5 h; 1.125 desde ahí
#let zopt(b) = if b <= 25 { 30 * b } else if b <= 47.5 { 750 + 50 / 3 * (b - 25) } else { 1125 }

#cetz.canvas({
  import cetz.draw: *
  ejes(65, 1250, 10, 200, [$b_1$ [h de corte/semana]], [$z^*$ [M\$/semana]])
  let guia = (paint: gris, thickness: 0.6pt, dash: "dotted")
  // quiebres y punto actual, con guías a los ejes
  for (b, et) in ((25, [25 h]), (47.5, [47,5 h])) {
    line(P(b, 0), P(b, zopt(b)), stroke: guia)
  }
  line(P(0, 750), P(25, 750), stroke: guia)
  line(P(0, 1125), P(47.5, 1125), stroke: guia)
  line(P(40, 0), P(40, 1000), P(0, 1000), stroke: guia)
  content(P(0, 1125), text(9pt)[1.125], anchor: "east", padding: (right: 0.15))
  // la función
  line(P(0, 0), P(25, 750), P(47.5, 1125), P(60, 1125), stroke: 2pt + azul)
  vert((25, 750)); vert((47.5, 1125))
  content(P(25, 750), text(10pt)[$(25, 750)$], anchor: "north-west", padding: (left: 0.2, top: 0.05))
  content(P(47.5, 1125), text(10pt)[$("47,5"; "1.125")$], anchor: "south", padding: (bottom: 0.15))
  // pendientes = precio sombra del corte en cada tramo
  content(P(11.5, 345), text(10pt, fill: azul)[pendiente\ 30 M\$/h], anchor: "north-west", padding: (left: 0.15))
  content(P(40.8, 900), box(fill: white, inset: 2pt, text(10pt, fill: azul)[pendiente\ $50 slash 3 approx "16,7"$ M\$/h]), anchor: "north-west")
  content(P(48.3, 1125), text(10pt, fill: azul)[pendiente 0 M\$/h], anchor: "north-west", padding: (top: 0.15))
  // punto actual
  circle(P(40, 1000), radius: 0.11, fill: naranja, stroke: none)
  content(P(40, 1000), text(10pt, fill: naranja)[actual: 40 h, $z = "1.000"$], anchor: "west", padding: (left: 0.25, top: 0.3))
})
