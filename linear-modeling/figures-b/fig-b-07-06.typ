#import "/_typst/common/figure-style.typ": *
#show: figura

// fig-b-07-06. Potencia de carga por bus y hora (lado B, cap. 7): plan óptimo (tabla del caso, costo 235,2 M$)
// y plan "cargar apenas llega" (costo 284,6 M$, pico 750 kW). Ambos verificados.
#let s = 8.5pt
#let opt = (
  (0, 0, 0, 0, 150, 100, 0, 150),
  (0, 0, 150, 50, 150, 0, 0, 0),
  (0, 0, 150, 90, 70, 90, 0, 0),
  (0, 0, 0, 0, 0, 150, 150, 0),
  (0, 0, 120, 0, 0, 80, 150, 0),
  (0, 0, 0, 150, 50, 0, 0, 120),
  (0, 0, 0, 130, 0, 0, 120, 150),
)
#let gre = (
  (150, 150, 100, 0, 0, 0, 0, 0),
  (150, 150, 50, 0, 0, 0, 0, 0),
  (150, 150, 100, 0, 0, 0, 0, 0),
  (0, 150, 150, 0, 0, 0, 0, 0),
  (0, 150, 150, 50, 0, 0, 0, 0),
  (0, 0, 150, 150, 20, 0, 0, 0),
  (0, 0, 0, 150, 150, 100, 0, 0),
)
#let tarifa = (150, 130, 100, 80, 80, 80, 100, 120)
#let horas = ("22–23", "23–0", "0–1", "1–2", "2–3", "3–4", "4–5", "5–6")
#let colores = (azul, naranja, verde, morado, gris, verde.lighten(55%), morado.lighten(50%))
#cetz.canvas({
  import cetz.draw: *
  let ux = 0.72
  let uy = 0.0062                      // cm por kW
  let ut = 0.031                       // cm por $/kWh (eje secundario)
  let W = 8 * ux
  let panel(x0, plan, titulo, nota) = {
    let X(i) = x0 + i * ux
    for w in range(0, 801, step: 200) {
      line((X(0), w * uy), (X(8), w * uy), stroke: (paint: claro, thickness: 0.4pt))
      content((X(0) - 0.1, w * uy), text(size: s)[#w], anchor: "east")
    }
    for v in range(0, 161, step: 40) {
      content((X(8) + 0.1, v * ut), text(size: s, fill: gris.darken(30%))[#v], anchor: "west")
    }
    line((X(0), 0), (X(8), 0), stroke: 0.6pt)
    line((X(0), 0), (X(0), 820 * uy), stroke: 0.6pt)
    line((X(8), 0), (X(8), 820 * uy), stroke: (paint: gris.darken(30%), thickness: 0.6pt))
    for t in range(8) {
      let acum = 0
      for b in range(7) {
        let v = plan.at(b).at(t)
        if v > 0 {
          rect((X(t) + 0.07, acum * uy), (X(t + 1) - 0.07, (acum + v) * uy),
            fill: colores.at(b), stroke: (paint: white, thickness: 0.4pt))
        }
        acum += v
      }
      content(((X(t) + X(t + 1)) / 2, -0.08), text(size: 7.5pt)[#horas.at(t)], anchor: "north-east", angle: 45deg)
    }
    // potencia contratada
    line((X(0), 420 * uy), (X(8), 420 * uy), stroke: (paint: naranja.darken(15%), thickness: 1.2pt, dash: "dashed"))
    // tarifa escalonada
    let pts = ()
    for t in range(8) { pts.push((X(t), tarifa.at(t) * ut)); pts.push((X(t + 1), tarifa.at(t) * ut)) }
    line(..pts, stroke: (paint: gris.darken(40%), thickness: 1.2pt))
    content(((X(0) + X(8)) / 2, 830 * uy), align(center, text(size: 9.5pt)[*#titulo*\ #text(size: s)[#nota]]), anchor: "south")
  }
  panel(0, opt, [Plan óptimo], [costo 235,2 M\$/noche; pico 420 kW])
  panel(W + 2.3, gre, [Cargar apenas llega], [costo 284,6 M\$/noche; pico 750 kW])
  // rótulos de ejes y líneas
  content((-0.95, 400 * uy), text(size: 9.5pt)[potencia [kW]], angle: 90deg)
  content((2 * W + 2.3 + 0.95, 80 * ut), text(size: 9.5pt, fill: gris.darken(30%))[tarifa [\$/kWh]], angle: -90deg)
  content((0.1, 420 * uy - 0.06), text(size: s, fill: naranja.darken(15%))[potencia\ contratada:\ 420 kW], anchor: "north-west")
  content((0.1, 150 * ut + 0.05), text(size: s, fill: gris.darken(40%))[tarifa], anchor: "south-west")
  // leyenda de buses
  let ly = -1.35
  for b in range(7) {
    let x = 1.0 + b * 1.45
    rect((x, ly), (x + 0.3, ly + 0.25), fill: colores.at(b), stroke: none)
    content((x + 0.38, ly + 0.12), text(size: s)[bus #(b + 1)], anchor: "west")
  }
  content((W + 1.15, ly - 0.15), text(size: 9.5pt)[hora de la noche], anchor: "north")
})
