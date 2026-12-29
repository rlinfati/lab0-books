// fig-02-01: abstraer (cap. 2). El sistema real es una forma irregular (como una ameba);
// el modelo es un polígono de pocos lados que se le aproxima.
#import "/_typst/common/figure-style.typ": *
#show: figura

#set text(10pt)
#cetz.canvas({
  import cetz.draw: *
  // sistema real: curva cerrada irregular
  // con entrantes y salientes que el modelo no sigue
  let real = ((0, 0), (1.3, -0.8), (1.9, -1.2), (2.2, -2.0), (2.8, -2.1), (3.1, -1.2),
              (3.5, -0.5), (4.6, 0.6), (4.3, 2.1), (5.1, 3.2), (4.0, 4.1), (3.45, 3.8),
              (3.1, 2.6), (2.55, 2.55), (2.2, 3.6), (1.1, 4.2), (-0.4, 3.3), (-0.2, 2.0), (-1.0, 1.0))
  catmull(..real, close: true, tension: 0.45, fill: claro.lighten(40%), stroke: 1.2pt + azul)
  // modelo: polígono que se aproxima
  let modelo = ((0.1, -0.3), (3.6, -0.6), (4.9, 1.2), (4.9, 3.5), (1.0, 4.0), (-0.9, 1.4))
  line(..modelo, close: true, stroke: (paint: naranja, thickness: 1.6pt), fill: none)
  for q in modelo { circle(q, radius: 0.07, fill: naranja, stroke: none) }
  // rótulos
  content((-1.0, 4.5), text(fill: azul, weight: "bold")[sistema real], anchor: "east")
  line((-0.9, 4.4), (-0.3, 3.45), stroke: 0.5pt + azul, mark: (end: "stealth", fill: azul))
  content((6.2, 0.4), text(fill: naranja, weight: "bold")[modelo], anchor: "west")
  line((6.1, 0.4), (4.35, 0.45), stroke: 0.5pt + naranja, mark: (end: "stealth", fill: naranja))
  content((2.0, 1.5), align(center, text(size: 9pt, fill: azul.darken(10%))[se deja fuera lo que\ no cambia la decisión]))
})
