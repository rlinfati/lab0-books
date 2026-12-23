#import "/_typst/common/figure-style.typ": *
#show: figura

// Operación óptima de la planta solar con batería (lado B, cap. 7).
// Solución verificada con HiGHS (ingreso 25.380 M$/día).
#let s = 9pt
#let v = (0, 0, 0, 0, 0, 0, 0, 10, 40, 70, 70, 50, 50, 50, 80, 80, 70, 40, 10, 0, 0, 0, 0, 0)
#let c = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20, 50, 50, 50, 20, 10, 0, 0, 0, 0, 0, 0, 0, 0)
#let e = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 50, 50, 30, 0)
#let st = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18, 63, 108, 153, 171, 180, 180, 180, 180, 130, 80, 30, 0, 0)
#cetz.canvas({
  import cetz.draw: *
  let ux = 0.44
  let W = 24 * ux
  // ---------- Panel superior: energía por hora ----------
  let uy = 0.04                       // cm por MWh
  let y0 = 5.9                        // altura del cero del panel superior
  let Y(v) = y0 + v * uy
  // franjas de carga y descarga
  rect((10 * ux, Y(-60)), (16 * ux, Y(95)), fill: verde.lighten(88%), stroke: none)
  rect((19 * ux, Y(-60)), (23 * ux, Y(95)), fill: naranja.lighten(88%), stroke: none)
  content((13 * ux, Y(95)), text(size: s, fill: verde.darken(10%))[carga (11 a 16)], anchor: "south")
  content((21 * ux, Y(95)), text(size: s, fill: naranja.darken(10%))[descarga (20 a 23)], anchor: "south")
  for w in (-50, 0, 50) {
    line((0, Y(w)), (W, Y(w)), stroke: (paint: claro, thickness: 0.4pt))
    content((-0.12, Y(w)), text(size: s)[#w], anchor: "east")
  }
  line((0, Y(-60)), (0, Y(95)), stroke: 0.6pt)
  line((0, Y(0)), (W, Y(0)), stroke: 0.6pt)
  for (i, _) in v.enumerate() {
    let (x0, x1) = (i * ux + 0.05, (i + 1) * ux - 0.05)
    if v.at(i) > 0 { rect((x0, Y(0)), (x1, Y(v.at(i))), fill: azul.lighten(35%), stroke: none) }
    if e.at(i) > 0 { rect((x0, Y(v.at(i))), (x1, Y(v.at(i) + e.at(i))), fill: naranja, stroke: none) }
    if c.at(i) > 0 { rect((x0, Y(0)), (x1, Y(-c.at(i))), fill: verde, stroke: none) }
  }
  line((0, Y(80)), (W, Y(80)), stroke: (paint: azul, thickness: 1pt, dash: "dashed"))
  content((0.15, Y(80) + 0.04), text(size: s, fill: azul)[límite de inyección: 80 MWh], anchor: "south-west")
  content((-0.9, Y(15)), text(size: 9.5pt)[energía [MWh]], angle: 90deg)
  // leyenda
  let lx = W + 0.3
  rect((lx, Y(70)), (lx + 0.3, Y(70) + 0.25), fill: azul.lighten(35%), stroke: none)
  content((lx + 0.4, Y(70) + 0.12), text(size: s)[venta directa $v_t$], anchor: "west")
  rect((lx, Y(40)), (lx + 0.3, Y(40) + 0.25), fill: naranja, stroke: none)
  content((lx + 0.4, Y(40) + 0.12), text(size: s)[descarga $e_t$], anchor: "west")
  rect((lx, Y(10)), (lx + 0.3, Y(10) + 0.25), fill: verde, stroke: none)
  content((lx + 0.4, Y(10) + 0.12), text(size: s)[carga $c_t$ (hacia abajo)], anchor: "west")

  // ---------- Panel inferior: estado de carga ----------
  let us = 0.0135                     // cm por MWh almacenado
  for w in (0, 60, 120, 180) {
    line((0, w * us), (W, w * us), stroke: (paint: claro, thickness: 0.4pt))
    content((-0.12, w * us), text(size: s)[#w], anchor: "east")
  }
  line((0, 0), (W, 0), stroke: 0.6pt)
  line((0, 0), (0, 200 * us), stroke: 0.6pt)
  line((0, 180 * us), (W, 180 * us), stroke: (paint: gris.darken(20%), thickness: 1pt, dash: "dashed"))
  content((0.15, 180 * us + 0.04), text(size: s, fill: gris.darken(25%))[capacidad: 180 MWh], anchor: "south-west")
  let pts = ((0, 0),)
  for (i, x) in st.enumerate() { pts.push(((i + 1) * ux, x * us)) }
  line(..pts, stroke: (paint: morado, thickness: 1.6pt))
  for (i, x) in st.enumerate() { circle(((i + 1) * ux, x * us), radius: 0.045, fill: morado, stroke: none) }
  content((-0.9, 100 * us), text(size: 9.5pt)[$s_t$ [MWh]], angle: 90deg)
  content((lx + 0.4, 120 * us), text(size: s, fill: morado)[estado de carga $s_t$\ (al final de la hora)], anchor: "west")
  for t in range(2, 25, step: 2) {
    content((t * ux, -0.12), text(size: s)[#t:00], anchor: "north")
  }
  content((W / 2, -0.55), text(size: 9.5pt)[hora del día], anchor: "north")
})
