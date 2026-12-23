#import "/_typst/common/figure-style.typ": *
#show: figura

// Diagrama de flujo de los arándanos de Collao Agro (lado B, cap. 5, ejercicio desarrollado), con la solución óptima.
#let s = 9.5pt
#cetz.canvas({
  import cetz.draw: *
  let caja(pos, nombre, cuerpo, ancho: 4.6, col: azul) = {
    rect((pos.at(0) - ancho / 2, pos.at(1) - 0.55), (pos.at(0) + ancho / 2, pos.at(1) + 0.55),
      radius: 0.12, stroke: (paint: col, thickness: 1pt), fill: white, name: nombre)
    content(pos, align(center, text(size: s, cuerpo)))
  }
  // Recuadro de la selección, común a fresco e IQF
  rect((2.75, -0.4), (5.35, 3.0), radius: 0.15,
    stroke: (paint: morado, thickness: 0.9pt, dash: "dashed"), fill: morado.lighten(92%))
  content((4.05, 3.05), text(size: 8.5pt, fill: morado)[Selección: 600 h-persona/semana], anchor: "south")

  caja((0, 0), "cosecha", [*Cosecha*\ 120 t/semana], ancho: 2.6)
  caja((8.6, 2.2), "fresco", [*Fresco*: 2.400 M\$/t\ embalaje $<=$ 60 t; 10 h-persona/t])
  caja((8.6, 0), "iqf", [*IQF*: 1.200 M\$/t\ túnel $<=$ 50 t; 2 h-persona/t])
  caja((8.6, -2.2), "jugo", [*Planta de jugos*: 300 M\$/t\ sin selección])

  let fl(a, b) = line(a, b, stroke: (paint: azul, thickness: 1.2pt), mark: (end: ">", fill: azul))
  fl("cosecha.east", "fresco.west")
  fl("cosecha.east", "iqf.west")
  fl("cosecha.east", "jugo.west")
  content((4.2, 1.6), text(size: s, fill: naranja)[$x_1 = 50$ t], anchor: "south-east")
  content((4.6, 0.25), text(size: s, fill: naranja)[$x_2 = 50$ t], anchor: "south")
  content((4.0, -1.45), text(size: s, fill: naranja)[$x_3 = 20$ t], anchor: "north-east")
})
