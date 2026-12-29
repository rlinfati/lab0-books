// fig-b-03-01: funciones convexa, cóncava (precio de las empanadas) y no convexa (lado B, cap. 3)
#import "/_typst/common/figure-style.typ": *
#show: figura

#let num(v) = { let s = str(v).replace(".", ","); if v >= 1000 { s.slice(0, s.len() - 3) + "." + s.slice(s.len() - 3) } else { s } }
#let rojo = rgb("#C0392B")
#set text(10pt)

// un panel: origen (ox, 0), ancho w, alto h; datos x en [0, xm], y en [0, ym]
#let panel(ox, xm, ym, dx, dy, f, xa, xb, titulo, xl, extra) = {
  import cetz.draw: *
  let (w, h) = (4.2, 3.2)
  let M(x, y) = (ox + x / xm * w, y / ym * h)
  line(M(0, 0), (ox + w + 0.3, 0), mark: (end: "stealth", fill: black), stroke: 0.7pt)
  line(M(0, 0), (ox, h + 0.3), mark: (end: "stealth", fill: black), stroke: 0.7pt)
  let x = dx
  while x <= xm { line(M(x, 0), (rel: (0, -0.08))); content((rel: (0, -0.22)), text(8.5pt, num(x))); x += dx }
  let y = dy
  while y <= ym { line(M(0, y), (rel: (-0.08, 0))); content((rel: (-0.06, 0)), text(8.5pt, num(y)), anchor: "east"); y += dy }
  content(M(0, 0), text(8.5pt)[0], anchor: "north-east", padding: 0.06)
  content((ox + w + 0.3, 0), xl, anchor: "north-east", padding: (top: 0.5))
  let n = 120
  let pts = range(n + 1).map(i => { let x = xa + (xb - xa) * i / n; M(x, f(x)) })
  line(..pts, stroke: 1.4pt + azul)
  extra(M)
  content((ox + w / 2, -1.15), titulo, anchor: "north")
}

#cetz.canvas({
  import cetz.draw: *
  // (a) convexa
  let fa(x) = calc.pow(x - 5, 2) + 2
  panel(0, 10, 27, 2, 5, fa, 0, 10, [(a) convexa: $f(x) = (x - 5)^2 + 2$], [$x$], M => {
    line(M(1.5, fa(1.5)), M(8.5, fa(8.5)), stroke: 1pt + verde)
    circle(M(1.5, fa(1.5)), radius: 0.06, fill: verde, stroke: none)
    circle(M(8.5, fa(8.5)), radius: 0.06, fill: verde, stroke: none)
    content(M(5, fa(1.5)), text(9pt, fill: verde)[segmento encima], anchor: "south", padding: 0.08)
  })
  // (b) cóncava
  let fb(p) = (p - 6) * (1000 - 50 * p)
  panel(5.8, 20, 2800, 4, 500, fb, 6, 20, [(b) cóncava: la utilidad $u(p)$], [$p$ [M\$/docena]], M => {
    line(M(8, fb(8)), M(18, fb(18)), stroke: 1pt + verde)
    circle(M(8, fb(8)), radius: 0.06, fill: verde, stroke: none)
    circle(M(18, fb(18)), radius: 0.06, fill: verde, stroke: none)
    content(M(13, fb(8)), text(9pt, fill: verde)[segmento debajo], anchor: "north", padding: 0.25)
    circle(M(13, 2450), radius: 0.07, fill: naranja, stroke: none)
    content(M(13, 2450), text(9pt, fill: naranja)[máximo $(13; 2.450)$], anchor: "south", padding: 0.08)
    content((5.8 - 0.1, 3.5), text(9pt)[$u$ [M\$/día]], anchor: "south-west")
  })
  // (c) ni convexa ni cóncava
  let fc(x) = calc.pow(x - 2, 2) * calc.pow(x - 8, 2) / 20 + x / 2
  panel(11.6, 10, 18, 2, 4, fc, 0, 10, [(c) no convexa: dos mínimos locales], [$x$], M => {
    circle(M(1.87, fc(1.87)), radius: 0.07, fill: naranja, stroke: none)
    circle(M(7.85, fc(7.85)), radius: 0.07, fill: rojo, stroke: none)
    content(M(1.3, 9.5), text(9pt, fill: naranja)[global], anchor: "west")
    line(M(1.9, 8.2), M(1.88, 2.2), stroke: 0.5pt + naranja)
    content(M(7.85, fc(7.85)), text(9pt, fill: rojo)[local], anchor: "north", padding: 0.12)
  })
})
