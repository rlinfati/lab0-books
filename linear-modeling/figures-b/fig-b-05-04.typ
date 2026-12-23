#import "/_typst/common/figure-style.typ": *
#show: figura

// Región factible del ejercicio de trigo y arándanos con regla de riesgo (lado B, cap. 5).
#let s = 9.5pt
#let (W, H) = (11, 6.5)
#let (X, Y) = (110, 50)
#let P(x, y) = (x * W / X, y * H / Y)
#let ang(m) = calc.atan(m * (H / Y) / (W / X))
#let gr = gris.darken(25%)
#cetz.canvas({
  import cetz.draw: *
  set-style(axes: (stroke: 0.6pt, tick: (stroke: 0.6pt)))
  plot.plot(
    size: (W, H),
    axis-style: "scientific-auto",
    x-min: 0, x-max: X, y-min: 0, y-max: Y,
    x-tick-step: 10, y-tick-step: 10,
    x-label: [$x_1$ [ha de trigo]],
    y-label: [$x_2$ [ha de arándano]],
    legend: none,
    {
      plot.annotate(background: true, {
        line((0, 0), (100, 0), (86, 14), (56, 24), close: true, fill: region, stroke: none)
      })
      plot.add(((50, 50), (100, 0)), style: (stroke: (paint: azul, thickness: 1.2pt)))
      plot.add(((0, 256 / 6), (110, 6)), style: (stroke: (paint: verde, thickness: 1.2pt)))
      plot.add(((0, 0), (110, 330 / 7)), style: (stroke: (paint: morado, thickness: 1.2pt)))
      plot.add(((0, 30), (110, 30)), style: (stroke: (paint: gr, thickness: 1pt, dash: "dotted")))
      plot.add(((48, 35.2 - 0.2 * 48), (100, 15.2)), style: (stroke: (paint: naranja, thickness: 1pt, dash: "dashed")))
      plot.add(((0, 0), (100, 0), (86, 14)), mark: "o", mark-size: 0.14,
        style: (stroke: none), mark-style: (fill: azul, stroke: none))
      plot.add(((56, 24),), mark: "o", mark-size: 0.24,
        style: (stroke: none), mark-style: (fill: naranja, stroke: none))
      plot.add(((38, 30),), mark: "x", mark-size: 0.26,
        style: (stroke: none), mark-style: (stroke: (paint: gr, thickness: 1.4pt)))
    },
  )
  // Rectas
  content(P(65.5, 41), text(size: s, fill: azul)[superficie], angle: ang(-1))
  content(P(18, 39.5), text(size: s, fill: verde)[agua], angle: ang(-1 / 3))
  content(P(89, 43.5), text(size: s, fill: morado)[arándano = 30 %\ de lo cultivado], angle: ang(3 / 7))
  content(P(108, 29), text(size: s, fill: gr)[regla errónea: $x_2 = 30$], anchor: "north-east")
  content(P(37, 29.2), text(size: s, fill: gr)[$(38, 30)$:\ 44 % de arándano], anchor: "north-east")
  content(P(77, 25.2), text(size: s, fill: naranja)[$z = 140.800$], angle: ang(-0.2))
  // Vértices
  content(P(1, 10.5), text(size: s)[$(0, 0)$, $z = 0$], anchor: "south-west")
  content(P(99, 1), text(size: s)[$(100, 0)$\ $z = 80.000$], anchor: "south-east")
  line(P(87, 14.5), P(89, 17), stroke: 0.5pt)
  content(P(89, 17), text(size: s)[$(86, 14)$\ $z = 124.800$], anchor: "south-west")
  line(P(57, 23), P(60, 13.5), stroke: (paint: naranja, thickness: 0.6pt))
  content(P(58, 13.5), text(size: s, fill: naranja)[*óptimo* $(56, 24)$\ $z = 140.800$], anchor: "north-west")
})
