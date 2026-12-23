#import "/_typst/common/figure-style.typ": *
#show: figura

// Región factible del ejemplo de pan de pascua y queques (cap. 5), con el
// rectángulo del modelo incorrecto (una cota por producto).
#let s = 9.5pt
#let (W, H) = (11, 7)
#let (X, Y) = (130, 45)
#let P(x, y) = (x * W / X, y * H / Y)
#let ang(m) = calc.atan(m * (H / Y) / (W / X))
#cetz.canvas({
  import cetz.draw: *
  set-style(axes: (stroke: 0.6pt, tick: (stroke: 0.6pt)))
  plot.plot(
    size: (W, H),
    axis-style: "scientific-auto",
    x-min: 0, x-max: X, y-min: 0, y-max: Y,
    x-tick-step: 20, y-tick-step: 10,
    x-label: [$x_1$ [cajas de pan de pascua/día]],
    y-label: [$x_2$ [cajas de queques/día]],
    legend: none,
    {
      plot.annotate(background: true, {
        rect((0, 0), (60, 30), fill: claro.lighten(55%), stroke: (paint: gris, thickness: 0.8pt, dash: "dotted"))
        line((0, 0), (60, 0), (24, 24), (0, 30), close: true, fill: region, stroke: none)
      })
      plot.add(((0, 40), (60, 0)), style: (stroke: (paint: azul, thickness: 1.2pt)))
      plot.add(((0, 30), (120, 0)), style: (stroke: (paint: verde, thickness: 1.2pt)))
      plot.add(((0, 36), (72, 0)), style: (stroke: (paint: naranja, thickness: 1pt, dash: "dashed")))
      plot.add(((0, 0), (60, 0), (0, 30)), mark: "o", mark-size: 0.14,
        style: (stroke: none), mark-style: (fill: azul, stroke: none))
      plot.add(((24, 24),), mark: "o", mark-size: 0.24,
        style: (stroke: none), mark-style: (fill: naranja, stroke: none))
      plot.add(((60, 30),), mark: "x", mark-size: 0.28,
        style: (stroke: none), mark-style: (stroke: (paint: gris, thickness: 1.4pt)))
    },
  )
  // Rectas
  content(P(9.5, 38.3), text(size: s, fill: azul)[horno], angle: ang(-2/3))
  content(P(92, 10.2), text(size: s, fill: verde)[glaseado: $1/15 x_1 + 4/15 x_2 = 8$], angle: ang(-1/4))
  content(P(68.5, 4.8), text(size: s, fill: naranja)[$z = 2.160$], angle: ang(-1/2))
  // Esquina del modelo incorrecto
  content(P(62, 31), text(size: s, fill: gris.darken(30%))[$(60, 30)$ del modelo incorrecto:\ infactible, 1,75 jornadas de horno], anchor: "south-west")
  // Vértices
  content(P(1.5, 0.8), text(size: s)[$(0, 0)$, $z = 0$], anchor: "south-west")
  content(P(58.5, 0.8), text(size: s)[$(60, 0)$, $z = 1.800$], anchor: "south-east")
  content(P(1.5, 27.5), text(size: s)[$(0, 30)$\ $z = 1.800$], anchor: "north-west")
  line(P(25, 25), P(33, 37.5), stroke: (paint: naranja, thickness: 0.6pt))
  content(P(33.5, 37.5), text(size: s, fill: naranja)[*óptimo* $(24, 24)$, $z = 2.160$], anchor: "west")
})
