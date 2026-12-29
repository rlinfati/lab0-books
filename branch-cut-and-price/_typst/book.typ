// Datos de este libro para las piezas comunes de la colección (_typst/common/ es un enlace a
// ../../_common/typst): portada, páginas iniciales, contratapa y encabezado del PDF.
#let titulo = [Del modelo entero a la solución]
#let subtitulo = [Ramificación, cortes, generación de columnas y filas para problemas combinatorios]

// Portada: título y subtítulo con sus cortes de línea
#let titulo-portada = [Del modelo entero \ a la solución]
#let subtitulo-portada = [Ramificación, cortes, generación de columnas \ y filas para problemas combinatorios]

// Dibujo de la portada (cover/generate-drawing.py lo genera; el SVG es una salida)
#let dibujo-portada = {
  place(top + left, dy: 145mm, image("../cover/integer-model-to-solution.svg", width: 100%, alt: "Una región con puntos enteros, un árbol de ramificación con el camino al óptimo y rollos cortados según tres patrones."))
}

// Texto de la contratapa
#let resumen = [
  Este libro está pensado para estudiantes de ingeniería, en especial de Ingeniería Industrial,
  que ya conocen el método simplex y la dualidad, y quieren entender cómo se resuelve un modelo
  con variables enteras. Todos los métodos parten de la misma idea: encerrar el valor óptimo entre
  la mejor solución conocida y una cota. El libro sigue, iteración por iteración y con números que
  se pueden reproducir, la ramificación y acotamiento, los planos de corte, la generación de
  columnas, la ramificación y precio, y la descomposición de Benders, en problemas de corte de
  rollos, rutas de vehículos y localización de instalaciones. Usted aprenderá a construir cotas
  válidas, a distinguir una solución óptima de una heurística y a leer con criterio el registro de
  un solver. Todos los ejemplos ocurren en Empresas Collao, un holding ficticio.
]

// DOI de Zenodo (none si aún no se asigna)
#let doi = none

// ISBN por lado (none hasta la primera edición)
#let isbn = (A: none, B: none)
// Materias de la ficha bibliográfica, de lo específico a lo general. Las dos formas de
// «investigación operativa» van a propósito, para que el libro se encuentre con ambas.
#let materias = ("Programación entera", "Ramificación y acotamiento", "Investigación operativa", "Investigación de operaciones")
