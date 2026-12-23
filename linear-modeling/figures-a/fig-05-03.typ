#import "/_typst/common/figure-style.typ": *
#show: figura

// Región factible del ejemplo de néctar y agua saborizada (cap. 5).
#let s = 9.5pt
#let (W, H) = (11, 7.5)
#let (X, Y) = (250, 500)
#let P(x, y) = (x * W / X, y * H / Y)
#let ang(m) = calc.atan(m * (H / Y) / (W / X))
#cetz.canvas({
  import cetz.draw: *
  set-style(axes: (stroke: 0.6pt, tick: (stroke: 0.6pt)))
  plot.plot(
    size: (W, H),
    axis-style: "scientific-auto",
    x-min: 0, x-max: X, y-min: 0, y-max: Y,
    x-tick-step: 50, y-tick-step: 100,
    x-label: [$x_1$ [cajas de néctar/día]],
    y-label: [$x_2$ [cajas de agua/día]],
    legend: none,
    {
      plot.annotate(background: true, {
        line((0, 100), (0, 360), (120, 240), (150, 180), (150, 100), close: true, fill: region, stroke: none)
      })
      plot.add(((0, 480), (240, 0)), style: (stroke: (paint: azul, thickness: 1.2pt)))
      plot.add(((0, 360), (250, 110)), style: (stroke: (paint: verde, thickness: 1.2pt)))
      plot.add(((150, 0), (150, 500)), style: (stroke: (paint: morado, thickness: 1.2pt)))
      plot.add(((0, 100), (250, 100)), style: (stroke: (paint: gris.darken(20%), thickness: 1.2pt)))
      plot.add(((95, 303.75), (205, 56.25)), style: (stroke: (paint: naranja, thickness: 1pt, dash: "dashed")))
      plot.add(((0, 100), (0, 360), (120, 240), (150, 100)), mark: "o", mark-size: 0.14,
        style: (stroke: none), mark-style: (fill: azul, stroke: none))
      plot.add(((150, 180),), mark: "o", mark-size: 0.24,
        style: (stroke: none), mark-style: (fill: naranja, stroke: none))
    },
  )
  // Rectas
  content(P(58, 400), text(size: s, fill: azul)[llenado: $2x_1 + x_2 = 480$], angle: ang(-2))
  content(P(208, 176), text(size: s, fill: verde)[cartones: $x_1 + x_2 = 360$], angle: ang(-1))
  content(P(158, 410), text(size: s, fill: morado)[mercado: $x_1 = 150$], angle: 90deg)
  content(P(3, 92), text(size: s, fill: gris.darken(20%))[contrato: $x_2 = 100$], anchor: "north-west")
  line(P(75, 100), P(75, 165), stroke: (paint: gris.darken(20%), thickness: 0.9pt), mark: (end: ">", fill: gris.darken(20%)))
  line(P(105, 100), P(105, 165), stroke: (paint: gris.darken(20%), thickness: 0.9pt), mark: (end: ">", fill: gris.darken(20%)))
  content(P(90, 130), text(size: 8.5pt, fill: gris.darken(30%))[factible])
  content(P(205, 30), text(size: s, fill: naranja)[$z = 2.070$], angle: ang(-2.25))
  // Vértices
  content(P(3, 108), text(size: s)[$(0, 100)$, $z = 400$], anchor: "south-west")
  content(P(3, 352), text(size: s)[$(0, 360)$\ $z = 1.440$], anchor: "north-west")
  content(P(115, 236), text(size: s)[$(120, 240)$\ $z = 2.040$], anchor: "north-east")
  content(P(147, 108), text(size: s)[$(150, 100)$\ $z = 1.750$], anchor: "south-east")
  line(P(152, 184), P(178, 300), stroke: (paint: naranja, thickness: 0.6pt))
  content(P(172, 300), text(size: s, fill: naranja)[*óptimo* $(150, 180)$\ $z = 2.070$], anchor: "south-west")
})
