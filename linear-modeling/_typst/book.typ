// Datos de este libro para las piezas comunes de la colección (_typst/common/ es un enlace a
// ../../_common/typst): portada, páginas iniciales, contratapa y encabezado del PDF.
#let titulo = [Del problema al modelo]
#let subtitulo = [Cómo plantear modelos de optimización lineal]

// Portada: título y subtítulo con sus cortes de línea
#let titulo-portada = [Del problema \ al modelo]
#let subtitulo-portada = [Cómo plantear modelos de \ optimización lineal]

// Dibujo de la portada (cover/generate-drawing.py lo genera; el SVG es una salida)
#let dibujo-portada = {
  place(top + left, dy: 145mm, image("../cover/reality-to-equations.svg", width: 100%, alt: "Una planta industrial y sus productos se transforman en líneas y nodos hasta formar una región factible con un vértice destacado."))
  place(top + left, dx: 128mm, dy: 147mm, block(width: 72mm)[
    #set text(size: 18pt)
    $ max quad c^T x $
    $ A x <= b $
    $ x >= 0 $
  ])
}

// Texto de la contratapa
#let resumen = [
  Este libro está pensado para estudiantes de ingeniería, en especial de Ingeniería
  Industrial, Ingeniería de Gestión o Ingeniería de Sistemas, que se enfrentan por primera vez a
  la investigación operativa. Enseña lo más difícil del oficio: mirar un problema real de
  producción, logística, energía o servicios y convertirlo en un modelo de optimización lineal
  correcto. Usted aprenderá a definir variables con su unidad, a escribir restricciones de
  capacidad, demanda, balance, mezcla y varios períodos, a usar índices para modelos grandes, a
  resolver con el método gráfico y con un solver, y a leer la solución con criterio: qué recurso
  limita, qué pasa si cambian los datos y qué se recomienda. Todos los ejemplos ocurren en
  Empresas Collao, un holding ficticio.
]

// DOI de Zenodo (none si aún no se asigna)
#let doi = "10.5281/zenodo.25530174"

// ISBN por lado (none hasta la primera edición)
#let isbn = (A: none, B: none)
// Materias de la ficha bibliográfica, de lo específico a lo general. Las dos formas de
// «investigación operativa» van a propósito, para que el libro se encuentre con ambas.
#let materias = ("Programación lineal", "Modelos matemáticos", "Programación matemática",
  "Investigación operativa", "Investigación de operaciones")
