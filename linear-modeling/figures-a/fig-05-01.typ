#import "/_typst/common/figure-style.typ": *
#show: figura

// Región factible del ejemplo de veladores y camarotes (cap. 5).
#let s = 9.5pt
#let (W, H) = (11, 7)
#let (X, Y) = (75, 25)
#let P(x, y) = (x * W / X, y * H / Y)           // datos -> lienzo
#let ang(m) = calc.atan(m * (H / Y) / (W / X))  // ángulo de una recta de pendiente m
#cetz.canvas({
  import cetz.draw: *
  set-style(axes: (stroke: 0.6pt, tick: (stroke: 0.6pt)))
  plot.plot(
    size: (W, H),
    axis-style: "scientific-auto",
    x-min: 0, x-max: X, y-min: 0, y-max: Y,
    x-tick-step: 10, y-tick-step: 5,
    x-label: [$x_1$ [veladores/semana]],
    y-label: [$x_2$ [camarotes/semana]],
    legend: none,
    {
      plot.annotate(background: true, {
        line((0, 0), (30, 0), (12, 12), (0, 16), close: true, fill: region, stroke: none)
      })
      plot.add(((0, 16), (48, 0)), style: (stroke: (paint: azul, thickness: 1.2pt)))
      plot.add(((0, 20), (30, 0)), style: (stroke: (paint: verde, thickness: 1.2pt)))
      plot.add(((0, 17.5), (70, 0)), style: (stroke: (paint: morado, thickness: 1.2pt)))
      plot.add(((0, 16.8), (42, 0)), style: (stroke: (paint: naranja, thickness: 1pt, dash: "dashed")))
      plot.add(((0, 0), (30, 0), (0, 16)), mark: "o", mark-size: 0.14,
        style: (stroke: none), mark-style: (fill: azul, stroke: none))
      plot.add(((12, 12),), mark: "o", mark-size: 0.24,
        style: (stroke: none), mark-style: (fill: naranja, stroke: none))
    },
  )
  // Etiquetas de las rectas, giradas en el sentido de cada recta
  content(P(50, 6.1), text(size: s, fill: morado)[tableros: $x_1 + 4x_2 = 70$], angle: ang(-1/4))
  content(P(35, 5.4), text(size: s, fill: azul)[router: $x_1 + 3x_2 = 48$], angle: ang(-1/3))
  content(P(15.2, 6.0), text(size: s, fill: verde)[terminación:\ $2x_1 + 3x_2 = 60$], angle: ang(-2/3))
  content(P(35.3, 0.6), text(size: s, fill: naranja)[$z = 840$], angle: ang(-0.4))
  // Vértices
  content(P(1, 0.4), text(size: s)[$(0, 0)$, $z = 0$], anchor: "south-west")
  content(P(29.3, 0.4), text(size: s)[$(30, 0)$, $z = 600$], anchor: "south-east")
  content(P(0.8, 14.6), text(size: s)[$(0, 16)$\ $z = 800$], anchor: "north-west")
  line(P(12.6, 12.6), P(21.5, 17.6), stroke: (paint: naranja, thickness: 0.6pt))
  content(P(22, 17.6), text(size: s, fill: naranja)[*óptimo* $(12, 12)$, $z = 840$], anchor: "west")
})
