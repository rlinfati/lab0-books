// Datos de este libro para las piezas comunes de la colección (_typst/common/ es un enlace a
// ../../_common/typst): portada, páginas iniciales, contratapa y encabezado del PDF.
#let titulo = [De las decisiones al modelo entero]
#let subtitulo = [Modelación entera y problemas clásicos de optimización combinatoria]

// Portada: título y subtítulo con sus cortes de línea
#let titulo-portada = [De las decisiones \ al modelo entero]
#let subtitulo-portada = [Modelación entera y problemas clásicos \ de optimización combinatoria]

// Dibujo de la portada (cover/generate-drawing.py lo genera; el SVG es una salida)
#let dibujo-portada = {
  place(top + left, dy: 145mm, image("../cover/decisions-to-integer-model.svg", width: 100%, alt: "Cinco interruptores de sí o no deciden qué pedidos lleva un camión y qué bodegas se abren en un plano."))
}

// Texto de la contratapa
#let resumen = [
  Este libro está pensado para estudiantes de ingeniería, en especial de Ingeniería
  Industrial, que ya saben plantear un modelo lineal con índices y resolverlo con un solver, y
  quieren modelar decisiones que no se pueden fraccionar: abrir o no abrir, asignar, ordenar.
  Comienza con las variables enteras y binarias, las relaciones lógicas, los costos fijos y las
  funciones por tramos, y sigue con los problemas clásicos de la optimización combinatoria:
  mochila, empaque, cubrimiento, localización, vendedor viajero, ruteo de vehículos y
  secuenciación. El hilo conductor es una pregunta: entre dos formulaciones correctas, ¿cuál es
  mejor? Usted aprenderá a formular, a comparar relajaciones, a elegir una M pequeña, a
  descubrir modelos que parecen correctos y no lo son, y a decir cuán buena es una solución.
  Todos los ejemplos ocurren en Empresas Collao, un holding ficticio.
]

// DOI de Zenodo (none si aún no se asigna)
#let doi = none

// ISBN por lado (none hasta la primera edición)
#let isbn = (A: none, B: none)
// Materias de la ficha bibliográfica, de lo específico a lo general. Las dos formas de
// «investigación operativa» van a propósito, para que el libro se encuentre con ambas.
#let materias = ("Programación entera", "Optimización combinatoria", "Investigación operativa", "Investigación de operaciones")
