// fig-05-04: otros métodos, sin números: un paso del elipsoide y los recorridos de las tres familias (cap. 5)
#import "../_typst/common/figure-style.typ": *
#show: figura

// región factible (cm), con la inclinación de la del caso; el óptimo es el vértice O
#let R = ((0, 0), (3.4, 0), (4.1, 1.5), (2.9, 3.5), (0, 3.9))
#let O = (2.9, 3.5)
#let camino(color) = (paint: color, thickness: 1.8pt)
#let flecha(color) = (end: "stealth", fill: color, scale: 1.0)

// --- un paso del elipsoide: círculo de centro C y radio r, cortado por la recta que pasa por C ---
#let C = (-0.75, 2.35)
#let r = 5.2
#let ang = 0deg              // dirección de la mitad que se conserva (hacia la región)
// elipse mínima que contiene la mitad conservada (dos dimensiones): centro a r/3, semiejes 2r/3 y 2r/raíz(3)
#let C1 = (C.at(0) + r / 3 * calc.cos(ang), C.at(1) + r / 3 * calc.sin(ang))

#cetz.canvas({
  import cetz.draw: *
  // (a) elipsoide
  group({
    scale(0.62)
    // mitad descartada
    arc((C.at(0), C.at(1) + r), start: 90deg, stop: 270deg, radius: r, fill: claro.lighten(45%), stroke: none, mode: "CLOSE")
    line(..R, close: true, fill: region, stroke: 0.8pt + azul)
    circle(C, radius: r, stroke: 1.1pt + gris)
    line((C.at(0), C.at(1) - r), (C.at(0), C.at(1) + r), stroke: (paint: gris, thickness: 1pt, dash: "dashed"))
    circle(C1, radius: (2 * r / 3, 2 * r / calc.sqrt(3)), stroke: 1.6pt + verde)
    circle(C, radius: 0.13, fill: white, stroke: 1.2pt + gris)
    circle(C1, radius: 0.13, fill: verde, stroke: none)
    line((C.at(0) - r / 3 - 0.15, C.at(1)), (C.at(0) - 0.2, C.at(1)), stroke: 0.5pt + gris)
    content((C.at(0) - r / 3 - 0.2, C.at(1)), text(fill: gris.darken(25%), size: 10pt)[centro 1:\ no factible], anchor: "east")
    content((C1.at(0) + 0.25, C1.at(1)), text(fill: verde, size: 10pt)[centro 2], anchor: "west")
    content((C.at(0) - 2.75, C.at(1) + 2.6), text(fill: gris.darken(25%), size: 10pt)[se descarta])
  })
  content((0.4, -3.0), text(weight: "bold", size: 10pt)[El elipsoide])
  // (b) las tres familias
  group({
    translate((6.0, -0.75))
    scale(1.15)
    line(..R, close: true, fill: region, stroke: 0.8pt + azul)
    // simplex: por el borde
    line((0, 0), (3.4, 0), stroke: camino(naranja), mark: flecha(naranja))
    line((3.4, 0), (4.1, 1.5), stroke: camino(naranja), mark: flecha(naranja))
    line((4.1, 1.5), (2.97, 3.38), stroke: camino(naranja), mark: flecha(naranja))
    // punto interior: por dentro
    let pi = ((0.7, 0.8), (1.75, 1.55), (2.35, 2.45), (2.7, 3.12))
    for i in range(pi.len() - 1) { line(pi.at(i), pi.at(i + 1), stroke: camino(verde), mark: flecha(verde)) }
    for p in pi { circle(p, radius: 0.055, fill: verde, stroke: none) }
    // primer orden: sale de la región y vuelve
    let po = ((0, 2.2), (0.9, 4.35), (2.6, 4.45), (3.75, 3.6), (3.35, 2.95), (2.75, 3.2), (2.8, 3.62))
    for i in range(po.len() - 1) { line(po.at(i), po.at(i + 1), stroke: camino(morado), mark: flecha(morado)) }
    circle((0, 2.2), radius: 0.055, fill: morado, stroke: none)
    for p in R { circle(p, radius: 0.06, fill: azul, stroke: none) }
    circle(O, radius: 0.1, fill: naranja, stroke: 0.6pt + white)
    content((4.05, 0.45), text(fill: naranja, size: 10pt)[simplex:\ por el borde], anchor: "west")
    content((1.35, 0.85), text(fill: verde, size: 10pt)[punto interior:\ por dentro], anchor: "west")
    content((3.95, 3.75), text(fill: morado, size: 10pt)[primer orden:\ sale y vuelve], anchor: "west")
  })
  content((8.4, -3.0), text(weight: "bold", size: 10pt)[Tres maneras de llegar al óptimo])
})
