#import "/_typst/common/figure-style.typ": *
#show: figura

// fig-b-07-05: plan óptimo del caso Fiestas Patrias (lado B, cap. 7). Verificado con HiGHS (97.404 M$).
#let s = 9pt
#let xp = (1680, 1600, 1780, 1840, 1500, 1000)
#let dp = (1000, 1000, 1200, 1400, 2000, 3000)
#let xq = (400, 500, 600, 700, 1000, 1500)
#let dq = (500, 500, 600, 700, 1000, 1500)
#let ip = (880, 1480, 2060, 2500, 2000, 0)
#let fechas = ("10–16 ago", "17–23 ago", "24–30 ago", "31 ago–6 sep", "7–13 sep", "14–20 sep")
#let miles(v) = {
  let t = str(int(v))
  if t.len() > 3 { t.slice(0, t.len() - 3) + "." + t.slice(t.len() - 3) } else { t }
}
#cetz.canvas({
  import cetz.draw: *
  let ux = 1.75                       // cm por semana
  let W = 6 * ux
  let cx(i) = (i + 0.5) * ux          // centro de la semana i (0..5)
  let bw = 0.42                       // ancho de cada barra
  // ---------- Panel superior: producción y demanda ----------
  let uy = 0.0016
  let y0 = 4.0
  let Y(v) = y0 + v * uy
  for w in range(0, 3001, step: 500) {
    line((0, Y(w)), (W, Y(w)), stroke: (paint: claro, thickness: 0.4pt))
    content((-0.12, Y(w)), text(size: s)[#miles(w)], anchor: "east")
  }
  line((0, Y(0)), (W, Y(0)), stroke: 0.6pt)
  line((0, Y(0)), (0, Y(3100)), stroke: 0.6pt)
  for i in range(6) {
    rect((cx(i) - bw - 0.02, Y(0)), (cx(i) - 0.02, Y(xp.at(i))), fill: azul.lighten(25%), stroke: none)
    rect((cx(i) + 0.02, Y(0)), (cx(i) + bw + 0.02, Y(xq.at(i))), fill: verde.lighten(30%), stroke: none)
  }
  // demanda: un trazo horizontal sobre cada barra, unidos por una línea
  let dem(d, sg, col) = {
    let pts = range(6).map(i => (cx(i) + sg * (bw / 2 + 0.02), Y(d.at(i))))
    line(..pts, stroke: (paint: col, thickness: 1pt, dash: "dashed"))
    for p in pts { circle(p, radius: 0.06, fill: white, stroke: (paint: col, thickness: 1pt)) }
  }
  dem(dp, -1, azul.darken(20%))
  dem(dq, 1, verde.darken(25%))
  content((-1.15, Y(1500)), text(size: 9.5pt)[docenas/semana], angle: 90deg)
  // leyenda
  let lx = 0.25
  rect((lx, Y(2850)), (lx + 0.3, Y(2850) + 0.22), fill: azul.lighten(25%), stroke: none)
  content((lx + 0.4, Y(2850) + 0.11), text(size: s)[pino: producción], anchor: "west")
  rect((lx, Y(2550)), (lx + 0.3, Y(2550) + 0.22), fill: verde.lighten(30%), stroke: none)
  content((lx + 0.4, Y(2550) + 0.11), text(size: s)[queso: producción], anchor: "west")
  line((lx + 3.2, Y(2850) + 0.11), (lx + 3.6, Y(2850) + 0.11), stroke: (paint: azul.darken(20%), thickness: 1pt, dash: "dashed"))
  circle((lx + 3.4, Y(2850) + 0.11), radius: 0.06, fill: white, stroke: (paint: azul.darken(20%), thickness: 1pt))
  content((lx + 3.7, Y(2850) + 0.11), text(size: s)[pino: demanda], anchor: "west")
  line((lx + 3.2, Y(2550) + 0.11), (lx + 3.6, Y(2550) + 0.11), stroke: (paint: verde.darken(25%), thickness: 1pt, dash: "dashed"))
  circle((lx + 3.4, Y(2550) + 0.11), radius: 0.06, fill: white, stroke: (paint: verde.darken(25%), thickness: 1pt))
  content((lx + 3.7, Y(2550) + 0.11), text(size: s)[queso: demanda], anchor: "west")

  // ---------- Panel inferior: inventario de pino ----------
  let ui = 0.0011
  for w in range(0, 2501, step: 500) {
    line((0, w * ui), (W, w * ui), stroke: (paint: claro, thickness: 0.4pt))
    content((-0.12, w * ui), text(size: s)[#miles(w)], anchor: "east")
  }
  line((0, 0), (W, 0), stroke: 0.6pt)
  line((0, 0), (0, 3000 * ui), stroke: 0.6pt)
  for i in range(6) {
    let v = ip.at(i)
    if v > 0 {
      rect((cx(i) - 0.35, 0), (cx(i) + 0.35, v * ui),
        fill: if v == 2500 { naranja } else { azul.lighten(45%) }, stroke: none)
    }
    content((cx(i), v * ui + 0.05), text(size: 8.5pt, fill: if v == 2500 { naranja } else { black })[#miles(v)#if v == 2500 [ (llena)]], anchor: "south")
  }
  line((0, 2500 * ui), (W, 2500 * ui), stroke: (paint: naranja, thickness: 1pt, dash: "dashed"))
  content((0.1, 2500 * ui + 0.04), text(size: s, fill: naranja)[capacidad de la cámara: 2.500 docenas], anchor: "south-west")
  content((-1.35, 1250 * ui), text(size: 9.5pt)[pino en cámara\ [docenas]], angle: 90deg)
  for i in range(6) {
    content((cx(i), -0.1), align(center, text(size: s)[*#(i + 1)*\ #text(size: 8pt)[#fechas.at(i)]]), anchor: "north")
  }
  content((W / 2, -0.95), text(size: 9.5pt)[semana], anchor: "north")
})
