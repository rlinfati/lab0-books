#import "/_typst/common/figure-style.typ": *
#show: figura

// El valor absoluto |x - 60| como el mayor de dos expresiones lineales (cap. 5, linealizaciones).
#let s = 9.5pt
#let (W, H) = (10, 6.5)
#let (X0, X1, Y0, Y1) = (0, 170, -70, 120)
#let P(x, y) = ((x - X0) * W / (X1 - X0), (y - Y0) * H / (Y1 - Y0))
#let ang(m) = calc.atan(m * (H / (Y1 - Y0)) / (W / (X1 - X0)))
#cetz.canvas({
  import cetz.draw: *
  set-style(axes: (stroke: 0.6pt, tick: (stroke: 0.6pt)))
  plot.plot(
    size: (W, H),
    axis-style: "scientific-auto",
    x-min: X0, x-max: X1, y-min: Y0, y-max: Y1,
    x-tick-step: 20, y-tick-step: 20,
    x-label: [posición $x$ [km]],
    y-label: [$f(x)$ [km]],
    legend: none,
    {
      plot.add(((0, 0), (170, 0)), style: (stroke: (paint: gris, thickness: 0.5pt)))
      plot.add(((0, -60), (170, 110)), style: (stroke: (paint: azul, thickness: 1pt, dash: "dashed")))
      plot.add(((0, 60), (130, -70)), style: (stroke: (paint: verde, thickness: 1pt, dash: "dashed")))
      plot.add(((0, 60), (60, 0), (170, 110)), style: (stroke: (paint: naranja, thickness: 2.4pt)))
      plot.add(((60, 0),), mark: "o", mark-size: 0.2,
        style: (stroke: none), mark-style: (fill: naranja, stroke: none))
    },
  )
  content(P(150, 76), text(size: s, fill: azul)[$x - 60$], angle: ang(1))
  content(P(116, -48), text(size: s, fill: verde)[$60 - x$], angle: ang(-1))
  content(P(118, 70), text(size: s, fill: naranja)[$f(x) = |x - 60|$], angle: ang(1))
  content(P(60, -24), text(size: s, fill: naranja)[vértice\ $(60, 0)$], anchor: "north")
  content(P(84, 112), text(size: s)[el valor absoluto es el mayor\ de dos valores lineales], anchor: "north")
})
