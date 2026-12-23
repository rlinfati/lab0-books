// fig-02-02: el ciclo de modelamiento (cap. 2)
#import "/_typst/common/figure-style.typ": *
#show: figura

#set text(10pt)
#cetz.canvas({
  import cetz.draw: *
  let R = 3.3
  let pos(a) = (R * 1.25 * calc.cos(a), R * calc.sin(a))
  let caja(nombre, a, cuerpo) = {
    content(pos(a), box(width: 3.1cm, inset: 5pt, stroke: 1pt + azul, fill: white, radius: 3pt,
      align(center, cuerpo)), name: nombre)
  }
  caja("e1", 90deg, [1\. Reconocer\ el problema])
  caja("e2", 30deg, [2\. Formular])
  caja("e3", -30deg, [3\. Construir])
  caja("e4", -90deg, [4\. Resolver])
  caja("e5", 150deg, [5\. Implementar])
  // rombo de validación
  let v = pos(-150deg)
  line((v.at(0), v.at(1) + 0.75), (v.at(0) + 1.25, v.at(1)), (v.at(0), v.at(1) - 0.75), (v.at(0) - 1.25, v.at(1)),
    close: true, stroke: 1pt + azul, fill: white, name: "rombo")
  content(v, [¿Validado?])
  let flecha = (end: "stealth", fill: black, scale: 1.1)
  let lleno = 0.9pt + black
  line("e1.east", "e2.north", stroke: lleno, mark: flecha)
  line("e2.south", "e3.north", stroke: lleno, mark: flecha)
  line("e3.south", "e4.east", stroke: lleno, mark: flecha)
  line("e4.west", (v.at(0) + 0.65, v.at(1) - 0.4), stroke: lleno, mark: flecha)
  line((v.at(0), v.at(1) + 0.75), "e5.south", stroke: lleno, mark: flecha)
  content((v.at(0) - 0.15, v.at(1) + 1.05), [sí], anchor: "east")
  line("e5.north", "e1.west", stroke: lleno, mark: flecha)
  // regresos "no" (punteados)
  let no = (paint: gris.darken(30%), thickness: 0.9pt, dash: "dotted")
  let ini = (v.at(0) + 1.25, v.at(1))
  bezier(ini, "e1.south", (-1.6, 0.2), stroke: no, mark: flecha)
  bezier(ini, "e2.south-west", (1.2, -1.8), stroke: no, mark: flecha)
  bezier(ini, "e3.west", (0.5, -2.6), stroke: no, mark: flecha)
  content((v.at(0) + 1.3, v.at(1) - 0.15), text(fill: gris.darken(30%))[no], anchor: "north-west")
  // validar -> resolver: mejorar la resolución (punteado naranja)
  let mejora = (paint: naranja, thickness: 0.9pt, dash: "dashed")
  bezier((v.at(0), v.at(1) - 0.75), "e4.south", (v.at(0) + 0.4, v.at(1) - 3.0), (0, -4.6), stroke: mejora, mark: (end: "stealth", fill: naranja, scale: 1.1))
  content((v.at(0) + 1.5, v.at(1) - 2.85), text(fill: naranja, size: 9pt)[mejorar la resolución], anchor: "north")
  // centro
  content((0.25, 0.75), text(style: "italic", fill: azul)[sistema real $<->$ modelo])
})
