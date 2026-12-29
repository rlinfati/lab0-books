// Datos de este libro para las piezas comunes de la colección (_typst/common/ es un enlace a
// ../../_common/typst): portada, páginas iniciales, contratapa y encabezado del PDF.
#let titulo = [De los nodos a la solución]
#let subtitulo = [Modelos y algoritmos de optimización en redes]

// Portada: título y subtítulo con sus cortes de línea
#let titulo-portada = [De los nodos \ a la solución]
#let subtitulo-portada = [Modelos y algoritmos \ de optimización en redes]

// Dibujo de la portada (cover/generate-drawing.py lo genera; el SVG es una salida)
#let dibujo-portada = {
  place(top + left, dy: 145mm, image("../cover/nodes-to-solution.svg", width: 100%, alt: "Una panadería y una tienda unidas por una red de cruces, con el camino más corto destacado."))
}

// Texto de la contratapa
#let resumen = [
  Este libro está pensado para estudiantes de ingeniería, en especial de Ingeniería
  Industrial, que ya saben plantear un modelo de optimización lineal y quieren aprovechar la
  estructura de los problemas que se pueden dibujar con nodos y arcos. Con una sola regla, el
  balance de cada nodo, presenta el transporte, el transbordo y la asignación; los caminos
  mínimos y los árboles de expansión mínima; el flujo máximo y su cuello de botella; el flujo de
  costo mínimo, que reúne a casi todos; y las redes en el tiempo, con inventarios, reemplazo de
  equipos y la ruta crítica de un proyecto. Usted aprenderá a seguir los algoritmos paso a paso,
  a explicar por qué su resultado es óptimo y a reconocer cuándo una red deja de bastar. No se
  necesitan conocimientos de teoría de grafos. Todos los ejemplos ocurren en Empresas Collao, un
  holding ficticio.
]

// DOI de Zenodo (none si aún no se asigna)
#let doi = none

// ISBN por lado (none hasta la primera edición)
#let isbn = (A: none, B: none)
// Materias de la ficha bibliográfica, de lo específico a lo general. Las dos formas de
// «investigación operativa» van a propósito, para que el libro se encuentre con ambas.
#let materias = ("Optimización en redes", "Teoría de grafos", "Investigación operativa", "Investigación de operaciones")
