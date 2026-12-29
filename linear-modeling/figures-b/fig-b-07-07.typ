#import "/_typst/common/figure-style.typ": *
#show: figura

// Potencia total por hora en cuatro planes de carga de los buses (lado B, cap. 7).
// Perfiles verificados con HiGHS (mínimo costo, lambda = 0,3 y mínimo pico) y por simulación
// (cargar apenas llega).
#let s = 8.5pt
#let horas = ("22–23", "23–0", "0–1", "1–2", "2–3", "3–4", "4–5", "5–6")
#let planes = (
  ((0, 0, 420, 420, 420, 420, 420, 420), azul, 2.2pt, none, [mínimo costo: 235,2 M\$; pico 420 kW]),
  ((0, 360, 360, 360, 360, 360, 360, 360), verde, 1.6pt, none, [combinado ($lambda = 0","3$): 248,4 M\$; pico 360 kW]),
  ((315, 315, 315, 315, 315, 315, 315, 315), morado, 1.6pt, "dashed", [mínimo pico: 264,6 M\$; pico 315 kW]),
  ((450, 750, 700, 350, 170, 100, 0, 0), naranja, 1.6pt, none, [cargar apenas llega: 284,6 M\$; pico 750 kW]),
)
#cetz.canvas({
  import cetz.draw: *
  let ux = 1.05
  let uy = 0.0068
  let W = 8 * ux
  for w in range(0, 801, step: 100) {
    line((0, w * uy), (W, w * uy), stroke: (paint: claro, thickness: 0.4pt))
    content((-0.1, w * uy), text(size: 9pt)[#w], anchor: "east")
  }
  line((0, 0), (W, 0), stroke: 0.6pt)
  line((0, 0), (0, 810 * uy), stroke: 0.6pt)
  for t in range(8) {
    content(((t + 0.5) * ux, -0.1), text(size: 9pt)[#horas.at(t)], anchor: "north")
  }
  content((W / 2, -0.55), text(size: 9.5pt)[hora de la noche], anchor: "north")
  content((-1.0, 400 * uy), text(size: 9.5pt)[potencia total [kW]], angle: 90deg)
  line((0, 420 * uy), (W, 420 * uy), stroke: (paint: gris.darken(30%), thickness: 1pt, dash: "dotted"))
  content((W - 0.05, 420 * uy + 0.04), text(size: s, fill: gris.darken(30%))[potencia contratada: 420 kW], anchor: "south-east")
  for (k, (p, col, th, dash, et)) in planes.enumerate() {
    let pts = ()
    for (t, v) in p.enumerate() { pts.push((t * ux, v * uy)); pts.push(((t + 1) * ux, v * uy)) }
    line(..pts, stroke: (paint: col, thickness: th, dash: dash))
    // leyenda
    let ly = 720 * uy - k * 0.38
    line((3.3 * ux, ly), (3.3 * ux + 0.5, ly), stroke: (paint: col, thickness: th, dash: dash))
    content((3.3 * ux + 0.6, ly), text(size: s)[#et], anchor: "west")
  }
  content((3.3 * ux, 720 * uy + 0.25), text(size: s)[*Plan: costo de energía por noche; pico*], anchor: "south-west")
})
