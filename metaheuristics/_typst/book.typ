// Datos de este libro para las piezas comunes de la colección (_typst/common/ es un enlace a
// ../../_common/typst): portada, páginas iniciales, contratapa y encabezado del PDF.
#let titulo = [De una solución a una mejor]
#let subtitulo = [Complejidad, heurísticas y metaheurísticas para problemas combinatorios]

// Portada: título y subtítulo con sus cortes de línea
#let titulo-portada = [De una solución \ a una mejor]
#let subtitulo-portada = [Complejidad, heurísticas y metaheurísticas \ para problemas combinatorios]

// Dibujo de la portada (cover/generate-drawing.py lo genera; el SVG es una salida)
#let dibujo-portada = {
  place(top + left, dy: 145mm, image("../cover/one-solution-to-a-better-one.svg", width: 100%, alt: "Un recorrido de reparto con un tramo muy largo, una bolita que escapa de un valle a otro más hondo y el recorrido óptimo."))
}

// Texto de la contratapa
#let resumen = [
  Muchos problemas de una empresa se describen en una línea y no se pueden resolver revisando todas las alternativas. Este libro enseña a encontrar buenas soluciones y a saber cuán buenas son. Parte por la complejidad: qué significa que un problema sea difícil y qué no. Después construye soluciones, las mejora con búsqueda local y escapa de los óptimos locales con recocido simulado, búsqueda tabú, cambios de vecindario, algoritmos genéticos y colonias de hormigas. Un solo caso, el reparto de Collao Café, permite seguir a mano cada método, con los números aleatorios a la vista. Los últimos capítulos enseñan a calibrar, comparar e informar con honestidad, y a adaptar lo aprendido a otro problema.
]

// DOI de Zenodo (none si aún no se asigna)
#let doi = none

// ISBN por lado (none hasta la primera edición)
#let isbn = (A: none, B: none)
// Materias de la ficha bibliográfica, de lo específico a lo general. Las dos formas de
// «investigación operativa» van a propósito, para que el libro se encuentre con ambas.
#let materias = ("Metaheurísticas", "Optimización combinatoria", "Investigación operativa", "Investigación de operaciones")
