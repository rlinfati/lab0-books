#import "/_typst/common/figure-style.typ": *
#show: figura

// Función objetivo del centro de distribución sobre la Ruta 5 (lado B, cap. 5).
// Valores en cada ciudad verificados: datos originales 4.385, 2.915, 2.165, 2.415, 4.115;
// Los Ángeles con 30 camiones 6.935, 4.940, 3.815, 3.690, 4.115.
#let s = 9.5pt
#let (W, H) = (10.5, 6.5)
#let (X0, X1, Y0, Y1) = (0, 170, 0, 7500)
#let P(x, y) = ((x - X0) * W / (X1 - X0), (y - Y0) * H / (Y1 - Y0))
#let a = (0, 35, 60, 85, 170)
#let f1 = (4385, 2915, 2165, 2415, 4115)
#let f2 = (6935, 4940, 3815, 3690, 4115)
#let ciudades = ("Parral", "San Carlos", "Chillán", "Bulnes", "Los Ángeles")
#let miles(v) = {
  let t = str(int(v))
  if t.len() > 3 { t.slice(0, t.len() - 3) + "." + t.slice(t.len() - 3) } else { t }
}
#cetz.canvas({
  import cetz.draw: *
  set-style(axes: (stroke: 0.6pt, tick: (stroke: 0.6pt)))
  plot.plot(
    size: (W, H),
    axis-style: "scientific-auto",
    x-min: X0, x-max: X1, y-min: Y0, y-max: Y1,
    x-ticks: a.zip(ciudades).map(((v, n)) => (v, align(center, [#v\ #text(size: 8.5pt, fill: gris.darken(25%))[#n]]))), x-tick-step: none,
    y-tick-step: 1000, y-format: miles,
    x-label: [posición del centro $x$ [km desde Parral]],
    y-label: [$f(x)$ [camión·km/semana]],
    legend: none,
    {
      for v in a { plot.add(((v, 0), (v, 7500)), style: (stroke: (paint: claro, thickness: 0.5pt))) }
      plot.add(a.zip(f1), mark: "o", mark-size: 0.12, style: (stroke: (paint: azul, thickness: 1.4pt)),
        mark-style: (fill: azul, stroke: none))
      plot.add(a.zip(f2), mark: "o", mark-size: 0.12, style: (stroke: (paint: verde, thickness: 1.4pt)),
        mark-style: (fill: verde, stroke: none))
      plot.add(((60, 2165), (85, 3690)), mark: "o", mark-size: 0.24,
        style: (stroke: none), mark-style: (fill: naranja, stroke: none))
    },
  )
  content(P(60, 1950), text(size: s, fill: naranja)[mínimo: $x = 60$\ $z = 2.165$], anchor: "north")
  content(P(87, 3950), text(size: s, fill: naranja)[mínimo: $x = 85$, $z = 3.690$], anchor: "south-west")
  content(P(128, 2700), text(size: s, fill: azul)[datos originales], anchor: "north")
  content(P(22, 6200), text(size: s, fill: verde)[Los Ángeles con\ 30 camiones/semana], anchor: "south-west")
})
