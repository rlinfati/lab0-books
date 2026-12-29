// Estilo común de las figuras de los lados A y B (se importa desde cada figures-a/fig-*.typ y figures-b/fig-*.typ).
// Cada figura se compila a SVG (figuras-?/fig-*.svg), que usan el PDF (Typst) y las slides (HTML).
#import "@preview/cetz:0.4.2"
#import "@preview/cetz-plot:0.1.3": plot, chart

// Colores de la colección
#let azul = rgb("#17354A")
#let naranja = rgb("#D76A35")
#let gris = rgb("#8A97A1")
#let claro = rgb("#C9D6DF")
#let region = naranja.lighten(75%)   // relleno de la región factible
#let verde = rgb("#3B7A57")
#let morado = rgb("#6B4C9A")
// Paleta para varias rectas o series, en este orden
#let paleta = (azul, naranja, verde, morado, gris)

// Página ajustada al dibujo, fondo blanco, misma tipografía que el libro
#let figura(cuerpo) = {
  set page(width: auto, height: auto, margin: 6pt, fill: white)
  set text(font: "Liberation Serif", size: 11pt, lang: "es", fallback: false)
  show math.equation: set text(font: "Libertinus Math")
  // ✓ y ☆ no existen en esas fuentes: se dibujan con el color y el tamaño del texto
  show "✓": it => context box(width: 0.75em, height: 0.65em, curve(
    stroke: (paint: text.fill, thickness: 0.1em, cap: "round", join: "round"),
    curve.move((0.08em, 0.35em)), curve.line((0.28em, 0.6em)), curve.line((0.68em, 0.02em)),
  ))
  show "☆": it => context box(width: 0.9em, height: 0.8em, baseline: 0.05em, polygon(
    stroke: (paint: text.fill, thickness: 0.06em, join: "round"),
    ..range(10).map(i => {
      let r = if calc.rem(i, 2) == 0 { 0.45em } else { 0.18em }
      let a = 90deg + i * 36deg
      (0.45em + r * calc.cos(a), 0.45em - r * calc.sin(a))
    }),
  ))
  cuerpo
}
