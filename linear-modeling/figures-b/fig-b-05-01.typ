#import "/_typst/common/figure-style.typ": *
#show: figura

// Región factible del ejercicio de empanadas de pino y de queso (lado B, cap. 5).
#let s = 9.5pt
#let (W, H) = (10, 8)
#let (X, Y) = (320, 320)
#let P(x, y) = (x * W / X, y * H / Y)
#let ang(m) = calc.atan(m * (H / Y) / (W / X))
#cetz.canvas({
  import cetz.draw: *
  set-style(axes: (stroke: 0.6pt, tick: (stroke: 0.6pt)))
  plot.plot(
    size: (W, H),
    axis-style: "scientific-auto",
    x-min: 0, x-max: X, y-min: 0, y-max: Y,
    x-tick-step: 50, y-tick-step: 50,
    x-label: [$x_1$ [docenas de pino/día]],
    y-label: [$x_2$ [docenas de queso/día]],
    legend: none,
    {
      plot.annotate(background: true, {
        line((0, 0), (200, 0), (200, 100), (120, 180), (0, 60), close: true, fill: region, stroke: none)
      })
      plot.add(((0, 0), (320, 320)), style: (stroke: (paint: gris, thickness: 0.5pt)))
      plot.add(((0, 300), (300, 0)), style: (stroke: (paint: azul, thickness: 1.2pt)))
      plot.add(((200, 0), (200, 320)), style: (stroke: (paint: morado, thickness: 1.2pt)))
      plot.add(((0, 60), (260, 320)), style: (stroke: (paint: verde, thickness: 1.2pt)))
      plot.add(((0, 200), (320, 200)), style: (stroke: (paint: gris.darken(20%), thickness: 1.2pt, dash: "dash-dotted")))
      plot.add(((40, 3360 / 12 - 400 / 12), (220, 3360 / 12 - 2200 / 12)),
        style: (stroke: (paint: naranja, thickness: 1pt, dash: "dashed")))
      plot.add(((0, 0), (200, 0), (200, 100), (0, 60)), mark: "o", mark-size: 0.14,
        style: (stroke: none), mark-style: (fill: azul, stroke: none))
      plot.add(((120, 180),), mark: "o", mark-size: 0.24,
        style: (stroke: none), mark-style: (fill: naranja, stroke: none))
    },
  )
  // Rectas
  content(P(271, 60), text(size: s, fill: azul)[horno: $x_1 + x_2 = 300$], angle: ang(-1))
  content(P(217, 40), text(size: s, fill: morado)[relleno:\ $x_1 = 200$], angle: 90deg)
  content(P(78, 108), text(size: s, fill: verde)[relación: $x_2 = x_1 + 60$], angle: ang(1))
  content(P(300, 272), text(size: 8.5pt, fill: gris.darken(10%))[$x_2 = x_1$], angle: ang(1))
  content(P(316, 206), text(size: s, fill: gris.darken(20%))[mercado: $x_2 = 200$\ (redundante)], anchor: "south-east")
  content(P(224, 117), text(size: s, fill: naranja)[$z = 3.360$], angle: ang(-10 / 12))
  // Vértices
  content(P(4, 6), text(size: s)[$(0, 0)$, $z = 0$], anchor: "south-west")
  content(P(195, 6), text(size: s)[$(200, 0)$, $z = 2.000$], anchor: "south-east")
  content(P(194, 96), text(size: s)[$(200, 100)$, $z = 3.200$], anchor: "north-east")
  content(P(4, 54), box(fill: region, inset: 1pt, text(size: s)[$(0, 60)$, $z = 720$]), anchor: "north-west")
  line(P(124, 178), P(213, 160), stroke: (paint: naranja, thickness: 0.6pt))
  content(P(214, 160), text(size: s, fill: naranja)[*óptimo* $(120, 180)$\ $z = 3.360$], anchor: "west")
})
