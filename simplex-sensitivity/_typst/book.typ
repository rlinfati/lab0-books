// Datos de este libro para las piezas comunes de la colección (_typst/common/ es un enlace a
// ../../_common/typst): portada, páginas iniciales, contratapa y encabezado del PDF.
#let titulo = [Del modelo a la solución]
#let subtitulo = [Cómo resolver e interpretar modelos de optimización lineal]

// Portada: título y subtítulo con sus cortes de línea
#let titulo-portada = [Del modelo \ a la solución]
#let subtitulo-portada = [Cómo resolver e interpretar \ modelos de optimización lineal]

// Dibujo de la portada (cover/generate-drawing.py lo genera; el SVG es una salida)
#let dibujo-portada = {
  place(top + left, dy: 145mm, image("../cover/model-to-solution.svg", width: 100%, alt: "Tres miradas de un modelo lineal: la región factible con el recorrido del simplex, una tabla simplex con su pivote y etiquetas de precio colgadas de los recursos."))
}

// Texto de la contratapa
#let resumen = [
  Este libro está pensado para estudiantes de ingeniería, en especial de Ingeniería
  Industrial, que ya saben plantear un modelo de optimización lineal y quieren entender cómo
  se resuelve y qué dicen sus resultados. Abre la caja negra del solver: el método simplex,
  por ecuaciones, en el gráfico y en tabla; el simplex dual, el método simplex principal de los
  solvers; cómo encontrar el primer vértice; la forma matricial; la dualidad, que pone precio
  a cada recurso; y el análisis de sensibilidad, que dice hasta dónde vale la solución cuando
  cambian los datos. Usted aprenderá a resolver modelos pequeños a mano, a probar que una
  solución es óptima y a leer con criterio el informe de un solver. Todos los ejemplos ocurren
  en Empresas Collao, un holding ficticio.
]

// DOI de Zenodo (none si aún no se asigna)
#let doi = "10.5281/zenodo.25533122"

// ISBN por lado (none hasta la primera edición)
#let isbn = (A: none, B: none)
// Materias de la ficha bibliográfica, de lo específico a lo general. Las dos formas de
// «investigación operativa» van a propósito, para que el libro se encuentre con ambas.
#let materias = ("Programación lineal", "Método simplex", "Investigación operativa",
  "Investigación de operaciones")
