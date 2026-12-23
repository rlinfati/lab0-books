#import "/_typst/common/figure-style.typ": *
#show: figura

// Línea de tiempo de un modelo de varios períodos con inventario (cap. 7).
#let s = 10pt
#cetz.canvas({
  import cetz.draw: *
  let (w, h, paso) = (1.9, 1.1, 3.2)
  let fl(a, b, col: azul) = line(a, b, stroke: (paint: col, thickness: 1.1pt), mark: (end: ">", fill: col))
  for t in range(1, 5) {
    let x = (t - 1) * paso
    rect((x, 0), (x + w, h), radius: 0.1, stroke: (paint: azul, thickness: 1pt), fill: claro.lighten(60%))
    content((x + w / 2, h / 2), text(size: s)[*Mes #t*])
    // producción que entra y demanda que sale
    fl((x + 0.5, h + 0.9), (x + 0.5, h), col: verde)
    content((x + 0.5, h + 0.95), text(size: s, fill: verde)[$x_#t$], anchor: "south")
    fl((x + w - 0.5, h), (x + w - 0.5, h + 0.9), col: naranja)
    content((x + w - 0.5, h + 0.95), text(size: s, fill: naranja)[$d_#t$], anchor: "south")
    // inventario al final del mes
    if t < 4 {
      fl((x + w, h / 2), (x + paso, h / 2))
      content((x + w + (paso - w) / 2, h / 2 + 0.08), text(size: s)[$I_#t$], anchor: "south")
    }
  }
  fl((-1.3, h / 2), (0, h / 2))
  content((-0.65, h / 2 + 0.08), text(size: s)[$I_0$], anchor: "south")
  content((-0.65, h / 2 - 0.08), text(size: 8.5pt, fill: gris.darken(25%))[(dato)], anchor: "north")
  let xf = 3 * paso + w
  fl((xf, h / 2), (xf + 1.3, h / 2))
  content((xf + 0.65, h / 2 + 0.08), text(size: s)[$I_4$], anchor: "south")
  content((xf + 0.15, h / 2 - 0.1), text(size: 8.5pt, fill: gris.darken(25%))[inventario final\ $>=$ mínimo], anchor: "north-west")
  // leyenda
  content((1.5 * paso + w / 2, -0.55), text(size: s)[inventario anterior + producción = demanda + inventario final], anchor: "north")
  content((1.5 * paso + w / 2, -1.15), text(size: s)[$I_(t-1) + x_t = d_t + I_t$], anchor: "north")
})
