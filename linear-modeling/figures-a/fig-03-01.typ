// fig-03-01: conjuntos convexos y no convexos (cap. 3)
#import "/_typst/common/figure-style.typ": *
#show: figura

#let rojo = rgb("#C0392B")
#set text(10pt)

#cetz.canvas({
  import cetz.draw: *
  let pt(p, n, a) = {
    circle(p, radius: 0.06, fill: azul, stroke: none)
    content(p, n, anchor: a, padding: 0.08)
  }
  let mover(dx, dy, p) = (p.at(0) + dx, p.at(1) + dy)
  // títulos de fila
  content((-0.4, 1.5), text(weight: "bold")[Convexos], anchor: "east")
  content((-0.4, -2.7), text(weight: "bold")[No convexos], anchor: "east")
  // (a) región factible de escritorios y estantes (escala 0,12 cm por mueble)
  let s = 0.12
  line((0, 0), (20 * s, 0), (10 * s, 20 * s), (0, 25 * s), close: true, fill: region, stroke: 0.8pt + azul)
  let (a1, b1) = ((3 * s, 18 * s), (15 * s, 4 * s))
  line(a1, b1, stroke: 1.2pt + verde)
  pt(a1, [A], "south-west"); pt(b1, [B], "south-west")
  content((1.2, -0.35), [(a) región factible], anchor: "north")
  // (b) círculo
  circle((5, 1.5), radius: 1.4, fill: region, stroke: 0.8pt + azul)
  let (a2, b2) = ((4.2, 2.3), (5.8, 0.6))
  line(a2, b2, stroke: 1.2pt + verde)
  pt(a2, [A], "south-east"); pt(b2, [B], "west")
  content((5, -0.35), [(b) círculo], anchor: "north")
  // (c) figura en L
  let y0 = -4.2
  line((0, y0), (3, y0), (3, y0 + 1), (1, y0 + 1), (1, y0 + 3), (0, y0 + 3), close: true, fill: region, stroke: 0.8pt + azul)
  let (a3, b3) = ((0.5, y0 + 2.5), (2.5, y0 + 0.5))
  line(a3, (1, y0 + 2), stroke: 1.2pt + verde)
  line((1, y0 + 2), (2, y0 + 1), stroke: 1.8pt + rojo)
  line((2, y0 + 1), b3, stroke: 1.2pt + verde)
  pt(a3, [A], "south-west"); pt(b3, [B], "south-west")
  content((2.1, y0 + 1.75), text(fill: rojo, 9pt)[sale del\ conjunto], anchor: "west")
  content((1.5, y0 - 0.35), [(c) figura en L], anchor: "north")
  // (d) dos rectángulos separados
  rect((3.6, y0), (4.8, y0 + 2.5), fill: region, stroke: 0.8pt + azul)
  rect((5.4, y0 + 0.5), (6.6, y0 + 3), fill: region, stroke: 0.8pt + azul)
  let (a4, b4) = ((4.2, y0 + 1.2), (6, y0 + 2))
  let t1 = (4.8 - 4.2) / (6 - 4.2)
  let t2 = (5.4 - 4.2) / (6 - 4.2)
  let m1 = (4.8, y0 + 1.2 + t1 * 0.8)
  let m2 = (5.4, y0 + 1.2 + t2 * 0.8)
  line(a4, m1, stroke: 1.2pt + verde)
  line(m1, m2, stroke: 1.8pt + rojo)
  line(m2, b4, stroke: 1.2pt + verde)
  pt(a4, [A], "north"); pt(b4, [B], "south")
  content((5.1, y0 - 0.35), [(d) dos partes separadas], anchor: "north")
  // recta real: {0} ∪ [10, 50]
  let yr = -6.3
  let u = 0.1
  line((-0.3, yr), (6.3, yr), stroke: 0.7pt, mark: (end: "stealth", fill: black))
  for t in range(0, 61, step: 10) {
    line((t * u, yr + 0.07), (t * u, yr - 0.07), stroke: 0.6pt)
    content((t * u, yr - 0.12), text(9pt, str(t)), anchor: "north")
  }
  line((10 * u, yr), (50 * u, yr), stroke: 4pt + naranja.lighten(30%))
  circle((0, yr), radius: 0.09, fill: naranja, stroke: none)
  circle((10 * u, yr), radius: 0.09, fill: naranja, stroke: none)
  circle((50 * u, yr), radius: 0.09, fill: naranja, stroke: none)
  content((6.45, yr), [unidades], anchor: "west")
  content((3, yr + 0.25), [producir 0 o entre 10 y 50: no convexo], anchor: "south")
})
