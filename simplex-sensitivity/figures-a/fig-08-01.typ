// fig-08-01: los 21 problemas de Karp, con sus reducciones (cap. 8)
// En la figura, los nombres 7, 8 y 11 van abreviados (completos en la tabla del capítulo); \n corta la línea.
// Fuente: Karp (1972), «Reducibility among combinatorial problems», figura 1 (p. 96); cada línea es
// una reducción del problema de la izquierda al de la derecha. Números: los de la lista de Karp (pp. 94-97).
#import "../_typst/common/figure-style.typ": *
#show: figura

// (número, nombre, nivel, fila): las hojas ocupan filas 0, 1, 2, ...; un nodo interno va al medio
// de sus hijos. El nivel es la distancia a la raíz.
#let nodos = (
  (1, "Satisfacibilidad", 0, none),
  (2, "Programación\nentera 0-1", 1, 0),
  (3, "Clique", 1, none),
  (4, "Empaquetamiento\nde conjuntos", 2, 1),
  (5, "Cobertura\nde nodos", 2, none),
  (6, "Cobertura\nde conjuntos", 3, 2),
  (7, "Nodos de\nretroalimentación", 3, 3),
  (8, "Arcos de\nretroalimentación", 3, 4),
  (9, "Circuito\nhamiltoniano\ndirigido", 3, none),
  (10, "Circuito\nhamiltoniano\nno dirigido", 4, 5),
  (11, "Satisfacibilidad\ncon ≤ 3 literales\npor cláusula", 1, none),
  (12, "Número\ncromático", 2, none),
  (13, "Cobertura\npor cliques", 3, 6),
  (14, "Cobertura\nexacta", 3, none),
  (15, "Conjunto\nde impacto", 4, 7),
  (16, "Árbol\nde Steiner", 4, 8),
  (17, "Emparejamiento\ntridimensional", 4, 9),
  (18, "Mochila", 4, none),
  (19, "Secuenciación\nde trabajos", 5, 10),
  (20, "Partición", 5, none),
  (21, "Corte\nmáximo", 6, 11),
)
// Reducciones (padre, hijo), como en la figura 1 de Karp
#let arcos = (
  (1, 2), (1, 3), (1, 11),
  (3, 4), (3, 5),
  (5, 6), (5, 7), (5, 8), (5, 9),
  (9, 10),
  (11, 12),
  (12, 13), (12, 14),
  (14, 15), (14, 16), (14, 17), (14, 18),
  (18, 19), (18, 20),
  (20, 21),
)

#let hijos(n) = arcos.filter(a => a.at(0) == n).map(a => a.at(1))
#let dato(n) = nodos.find(x => x.at(0) == n)
// Fila de un nodo: la suya si es hoja; si no, el promedio de la primera y la última de sus hijos
#let fila(n) = {
  let d = dato(n)
  if d.at(3) != none { d.at(3) } else {
    let h = hijos(n)
    (fila(h.first()) + fila(h.last())) / 2
  }
}

#let dx = 2.55     // distancia entre niveles
#let dy = -1.15    // distancia entre filas

#cetz.canvas(length: 1cm, {
  import cetz.draw: *
  set-style(stroke: (paint: gris, thickness: 0.7pt))
  for (n, nombre, nivel, _) in nodos {
    let raiz = n == 1
    content(
      (nivel * dx, fila(n) * dy),
      anchor: "west",
      name: "n" + str(n),
      box(inset: (x: 2.5pt, y: 2pt), stroke: (paint: if raiz { naranja } else { azul }, thickness: 0.6pt),
        radius: 2pt, fill: white,
        text(size: 8.2pt, fill: azul, hyphenate: false)[
          #text(weight: "bold", fill: naranja)[#n] #nombre
        ]),
    )
  }
  for (p, h) in arcos {
    line("n" + str(p) + ".east", "n" + str(h) + ".west")
  }
})
