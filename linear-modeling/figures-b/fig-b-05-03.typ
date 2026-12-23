#import "/_typst/common/figure-style.typ": *
#show: figura

// Diagrama de flujo de la planta de pellet para un alimento k (lado B, cap. 5).
#let s = 9.5pt
#let gr = gris.darken(25%)
#cetz.canvas({
  import cetz.draw: *
  let (w, h, paso) = (2.5, 1.0, 4.3)
  let nombres = ("Mezcla", "Extrusora", "Secador", "Recubrimiento", "Alimento")
  for (i, n) in nombres.enumerate() {
    let x = i * paso
    let final = i == 4
    rect((x - w / 2, -h / 2), (x + w / 2, h / 2), radius: 0.1,
      stroke: (paint: if final { gr } else { azul }, thickness: 1pt),
      fill: if final { white } else { claro.lighten(60%) }, name: "c" + str(i))
    content((x, 0), text(size: s)[*#n*])
  }
  let fl(a, b, col: azul) = line(a, b, stroke: (paint: col, thickness: 1.1pt), mark: (end: ">", fill: col))
  // Flujos principales, con la materia seca que llevan
  let principales = (
    ([$M_k$], [mezcla\ 10 % humedad], [$0","9 M_k$]),
    ([$E_k$], [extruido\ 25 % humedad], [$0","75 E_k$]),
    ([$S_k$], [pellet seco\ 10 % humedad], [$0","9 S_k$]),
    ([$P_k$], [alimento\ terminado], none),
  )
  for (i, (v, d, ms)) in principales.enumerate() {
    let x0 = i * paso + w / 2
    let x1 = (i + 1) * paso - w / 2
    fl((x0, 0), (x1, 0))
    content(((x0 + x1) / 2, 0.08), text(size: s)[#v], anchor: "south")
    if ms != none {
      content(((x0 + x1) / 2, -1.45), text(size: 8.5pt, fill: gr)[#ms], anchor: "north")
    }
    content(((x0 + x1) / 2, -0.62), align(center, text(size: 8pt)[#d]), anchor: "north")
  }
  // Entradas y salidas laterales
  fl((paso, 1.7), (paso, h / 2), col: verde)
  content((paso, 1.75), text(size: s, fill: verde)[$G_k$: agua y vapor], anchor: "south")
  fl((2 * paso, h / 2), (2 * paso, 1.7), col: naranja)
  content((2 * paso, 1.75), text(size: s, fill: naranja)[$V_k$: agua evaporada], anchor: "south")
  fl((3 * paso, 1.7), (3 * paso, h / 2), col: morado)
  content((3 * paso, 1.75), text(size: s, fill: morado)[$O_k$: aceite], anchor: "south")
  content((2 * paso, -2.2), text(size: 8.5pt, fill: gr)[En gris, la materia seca de cada flujo: se conserva en la extrusora y en el secador ($0","9 M_k = 0","75 E_k = 0","9 S_k$).], anchor: "north")
})
