// fig-04-01: una variable, la recta real (pan amasado, cap. 4)
#import "/_typst/common/figure-style.typ": *
#show: figura

#let s = 0.17          // cm por bandeja/día
#let X(x) = x * s
#set text(10pt)

#cetz.canvas({
  import cetz.draw: *
  // semirrectas, una por fila: (fila y, desde, hacia, color, etiqueta)
  let filas = (
    (3.0, 0, 62, azul, [$x >= 0$]),
    (2.35, 20, 62, azul, [contrato: $x >= 20$]),
    (1.7, 50, -2, gris, [harina: $x <= 50$ (redundante)]),
    (1.05, 48, -2, azul, [horno: $x <= 48$]),
  )
  for (y, a, b, c, et) in filas {
    line((X(a), y), (X(b), y), stroke: 1.4pt + c, mark: (end: "stealth", fill: c))
    circle((X(a), y), radius: 0.07, fill: c, stroke: none)
    line((X(a), y), (X(a), 0), stroke: (paint: c.lighten(40%), thickness: 0.5pt, dash: "dotted"))
    if b > a {
      content((X(a), y), text(fill: c, et), anchor: "east", padding: (right: 0.2))
    } else {
      content((X(a), y), text(fill: c, et), anchor: "west", padding: (left: 0.2))
    }
  }
  // recta principal
  line((X(-2), 0), (X(62), 0), stroke: 0.8pt, mark: (end: "stealth", fill: black))
  for t in range(0, 61, step: 10) {
    line((X(t), 0.08), (X(t), -0.08), stroke: 0.6pt)
    content((X(t), -0.12), text(9pt, str(t)), anchor: "north")
  }
  content((X(62), 0), [$x$ [bandejas/día]], anchor: "west", padding: (left: 0.15))
  // región factible [20, 48]
  line((X(20), 0), (X(48), 0), stroke: 4pt + naranja.lighten(45%))
  circle((X(20), 0), radius: 0.1, fill: azul, stroke: none)
  circle((X(48), 0), radius: 0.13, fill: naranja, stroke: none)
  content((X(34), 0.12), text(fill: naranja)[región factible $[20, 48]$], anchor: "south")
  content((X(20), -0.55), [$z = 120$ M\$/día], anchor: "north")
  content((X(48), -0.55), text(fill: naranja, weight: "bold")[óptimo: $x^* = 48$, $z = 288$ M\$/día], anchor: "north")
  // dirección de mejora
  line((X(24), -1.35), (X(40), -1.35), stroke: 1pt + naranja, mark: (end: "stealth", fill: naranja))
  content((X(40), -1.35), text(fill: naranja)[$z = 6 x$ crece hacia la derecha], anchor: "west", padding: (left: 0.15))
})
