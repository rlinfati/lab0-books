#import "/_typst/common/figure-style.typ": *
#show: figura

// Pronóstico de generación y precio de la planta solar (lado B, cap. 7).
#let s = 9pt
#let g = (0, 0, 0, 0, 0, 0, 0, 10, 40, 70, 90, 100, 100, 100, 100, 90, 70, 40, 10, 0, 0, 0, 0, 0)
#let p = (55, 50, 45, 45, 50, 60, 70, 45, 20, 8, 5, 3, 3, 3, 6, 8, 15, 40, 80, 100, 110, 100, 90, 70)
#cetz.canvas({
  import cetz.draw: *
  let ux = 0.44                 // cm por hora
  let uy = 0.05                 // cm por MWh (eje izquierdo)
  let up = 0.05                 // cm por M$/MWh (eje derecho)
  let W = 24 * ux
  let Hmax = 120 * uy
  // grilla y ejes
  for v in range(0, 121, step: 20) {
    line((0, v * uy), (W, v * uy), stroke: (paint: claro, thickness: 0.4pt))
    content((-0.12, v * uy), text(size: s)[#v], anchor: "east")
    content((W + 0.12, v * up), text(size: s, fill: naranja)[#v], anchor: "west")
  }
  line((0, 0), (W, 0), stroke: 0.6pt)
  line((0, 0), (0, Hmax), stroke: 0.6pt)
  line((W, 0), (W, Hmax), stroke: (paint: naranja, thickness: 0.6pt))
  for t in range(1, 25) {
    if calc.rem(t, 2) == 0 {
      content(((t - 0.5) * ux, -0.12), text(size: s)[#t], anchor: "north")
    }
  }
  content((W / 2, -0.6), text(size: 9.5pt)[hora $t$ (intervalo que termina a las $t$:00)], anchor: "north")
  content((-0.85, Hmax / 2), text(size: 9.5pt, fill: azul)[generación $g_t$ [MWh]], angle: 90deg)
  content((W + 0.95, Hmax / 2), text(size: 9.5pt, fill: naranja)[precio $p_t$ [M\$/MWh]], angle: -90deg)
  // barras de generación; la parte sobre 80 MWh, sombreada
  for (i, v) in g.enumerate() {
    let x0 = i * ux + 0.05
    let x1 = (i + 1) * ux - 0.05
    if v > 0 {
      rect((x0, 0), (x1, calc.min(v, 80) * uy), fill: azul.lighten(35%), stroke: none)
    }
    if v > 80 {
      rect((x0, 80 * uy), (x1, v * uy), fill: verde.lighten(55%), stroke: (paint: verde, thickness: 0.5pt))
    }
  }
  // límite de inyección
  line((0, 80 * uy), (W, 80 * uy), stroke: (paint: azul, thickness: 1pt, dash: "dashed"))
  content((0.15, 80 * uy + 0.05), text(size: s, fill: azul)[límite de inyección: 80 MWh], anchor: "south-west")
  // precio, escalonado
  let pts = ()
  for (i, v) in p.enumerate() { pts.push((i * ux, v * up)); pts.push(((i + 1) * ux, v * up)) }
  line(..pts, stroke: (paint: naranja, thickness: 1.4pt))
  // anotación del vertimiento
  line((10.5 * ux, 90 * uy + 0.05), (9.6 * ux, 108 * uy), stroke: (paint: verde, thickness: 0.6pt))
  content((9.8 * ux, 108 * uy), text(size: s, fill: verde.darken(10%))[se vierte si no hay batería\ (horas 11 a 16)], anchor: "south-east")
  content((5.5 * ux, 72 * up), text(size: s, fill: naranja)[precio], anchor: "south")
})
