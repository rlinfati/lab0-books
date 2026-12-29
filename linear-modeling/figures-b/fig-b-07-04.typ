#import "/_typst/common/figure-style.typ": *
#show: figura

// Flujo de caja del plan de tesorería de enero a mayo (lado B, cap. 7), solución óptima
// verificada con HiGHS: C6 = 205,20 MM$.
#let s = 9pt
#let gr = gris.darken(25%)
#cetz.canvas({
  import cetz.draw: *
  let dx = 2.4
  let X(t) = (t - 1) * dx
  let k = 0.0032                    // cm por MM$ en las flechas del flujo operacional
  let meses = ("Enero", "Febrero", "Marzo", "Abril", "Mayo", "1 de junio")
  // eje del tiempo
  line((-0.6, 0), (X(6) + 0.6, 0), stroke: 0.8pt, mark: (end: ">", fill: black))
  for t in range(1, 7) {
    line((X(t), 0.08), (X(t), -0.08), stroke: 0.8pt)
  }
  // flujo operacional f_t
  let f = (450, 50, -150, -650, 400)
  for (i, v) in f.enumerate() {
    let t = i + 1
    let col = if v > 0 { verde } else { naranja }
    line((X(t), 0), (X(t), v * k), stroke: (paint: col, thickness: 1.6pt), mark: (end: ">", fill: col))
    let txt = if v > 0 [$+#v$] else [$-#(-v)$]
    if calc.abs(v) < 100 {
      content((X(t) - 0.1, -0.15), text(size: s, fill: col)[$f_#t = #txt$], anchor: "north-west")
    } else {
      // una flecha corta no deja espacio al rótulo de dos líneas: se cuelga del eje
      if calc.abs(v) < 200 {
        content((X(t) - 0.08, -0.12), text(size: s, fill: col)[$f_#t$\ #txt], anchor: "north-east")
      } else {
        content((X(t) - 0.08, v * k / 2), text(size: s, fill: col)[$f_#t$\ #txt], anchor: "east")
      }
    }
  }
  // depósitos (arcos sobre el eje): desde, hasta, altura, texto
  let arco(t0, t1, alto, et, col: azul, abajo: false, rotulo-abajo: false) = {
    let (a, b) = (X(t0) + 0.15, X(t1) - 0.15)
    let sg = if abajo { -1 } else { 1 }
    bezier((a, 0), (b, 0), (a + 0.25, sg * alto), (b - 0.25, sg * alto),
      stroke: (paint: col, thickness: 1.1pt), mark: (end: ">", fill: col))
    if rotulo-abajo {
      content(((a + b) / 2, -0.12), align(center, text(size: s, fill: col, et)), anchor: "north")
    } else {
      content(((a + b) / 2, sg * (alto * 0.75 + 0.08)), text(size: s, fill: col, et),
        anchor: if abajo { "north" } else { "south" })
    }
  }
  arco(1, 2, 1.0, [30 días:\ 99,01\ → 99,40], rotulo-abajo: true)   // el arco de 90 días pasa por arriba
  arco(2, 3, 1.0, [30 días: 149,40\ → 150,00])
  arco(1, 4, 3.0, [90 días: 400,99 en enero → 407,01 en abril])
  arco(5, 6, 1.0, [30 días: 154,58\ → 155,20])
  arco(4, 5, 1.2, [crédito: 242,99\ + interés 2,43], col: morado, abajo: true)
  // meses y caja
  for (i, m) in meses.enumerate() {
    let t = i + 1
    content((X(t), -2.35), text(size: s)[*#m*], anchor: "north")
    let c = if t < 6 [50,00] else [*205,20*]
    content((X(t), -2.85), text(size: s, fill: if t < 6 { gr } else { naranja })[$C_#t$ = #c], anchor: "north")
  }
  content((-1.0, -2.85), text(size: s, fill: gr)[caja [MM\$]:], anchor: "north-east")
  content((-1.0, -2.35), text(size: s)[mes:], anchor: "north-east")
})
