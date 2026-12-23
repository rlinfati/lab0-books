#import "/_typst/common/figure-style.typ": *
#show: figura

// Diagrama de flujo del molino y la panadería de Collao Alimentos (cap. 5).
#let s = 9.5pt
#let gr = gris.darken(25%)
#cetz.canvas({
  import cetz.draw: *
  let caja(pos, nombre, cuerpo, ancho: 2.6, alto: 1.2, col: azul, relleno: claro.lighten(60%)) = {
    rect((pos.at(0) - ancho / 2, pos.at(1) - alto / 2), (pos.at(0) + ancho / 2, pos.at(1) + alto / 2),
      radius: 0.1, stroke: (paint: col, thickness: 1pt), fill: relleno, name: nombre)
    content(pos, align(center, text(size: s, cuerpo)))
  }
  let venta(pos, nombre, cuerpo) = caja(pos, nombre, cuerpo, ancho: 2.3, alto: 0.8, col: gr, relleno: white)
  let fl(a, b, col: azul, dash: none) = line(a, b,
    stroke: (paint: col, thickness: 1.1pt, dash: dash), mark: (end: ">", fill: col))
  let et(pos, cuerpo, anchor: "south") = content(pos, text(size: s, cuerpo), anchor: anchor)

  caja((-0.2, 0), "molino", [*Molino*\ 0,75 t harina/t trigo\ 0,23 t afrecho/t trigo], ancho: 3.3, alto: 1.5)
  circle((4.6, 0), radius: 0.55, stroke: (paint: azul, thickness: 1pt), fill: white, name: "harina")
  content((4.6, 0), text(size: s)[Harina])
  caja((9.0, -1.6), "pan", [*Panadería*\ 1,4 t pan/t harina])
  venta((9.0, 1.6), "sacos", [Venta en sacos])
  venta((13.2, -1.6), "vpan", [Venta de pan])
  venta((-0.2, -2.6), "afrecho", [Venta de afrecho])

  // Trigo
  fl((-4.2, 0), "molino.west")
  et((-2.95, 0.05), [$T$ (trigo)\ [t/día]])
  // Harina
  fl("molino.east", "harina.west")
  et((2.45, 0.05), [$H$ [t/día]])
  // Afrecho
  fl("molino.south", "afrecho.north")
  et((0.12, -1.5), [$A$ (afrecho) [t/día]], anchor: "west")
  // Merma
  fl("molino.north", (-0.2, 2.0), col: gr, dash: "dashed")
  et((0.12, 1.55), text(fill: gr)[merma 2 %], anchor: "west")
  // Destinos de la harina
  fl("harina.north-east", "sacos.west")
  et((6.4, 1.05), [$H^v$ [t/día]], anchor: "south-east")
  fl("harina.south-east", "pan.west")
  et((6.4, -1.05), [$H^p$ [t/día]], anchor: "north-east")
  // Otros insumos de la panadería
  fl((9.0, -3.5), "pan.south", col: gr, dash: "dashed")
  et((9.12, -3.2), text(fill: gr)[agua, levadura, sal], anchor: "west")
  // Pan
  fl("pan.east", "vpan.west")
  et((11.0, -1.55), [$P$ (pan)\ [t/día]])
})
