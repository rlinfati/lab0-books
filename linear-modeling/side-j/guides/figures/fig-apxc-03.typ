// fig-apxc-03: cuadro «Parámetros de Solver» configurado para el ejemplo de escritorios y estantes.
// Esquema dibujado con código (no es una captura).
#import "excel-ui.typ": *
#show: esquema

#let fila(rotulo, cuerpo) = grid(columns: (4.3cm, 1fr), align: horizon, rotulo, cuerpo)

#ventana("Parámetros de Solver", ancho: 12.5cm, {
  set par(leading: 0.6em)
  fila([Establecer objetivo:], campo("$B$10", ancho: 3.2cm))
  v(6pt)
  fila([Para:], [#opcion(true, [Máx]) #h(14pt) #opcion(false, [Mín])])
  v(6pt)
  [Cambiando las celdas de variables:]
  v(2pt)
  campo("$B$8:$C$8")
  v(6pt)
  [Sujeto a las restricciones:]
  v(2pt)
  grid(columns: (1fr, 3.5cm), column-gutter: 8pt,
    block(width: 100%, height: 2.4cm, stroke: 0.6pt + borde, fill: white, inset: 5pt, {
      set text(font: "Liberation Mono", size: 8.5pt)
      set par(leading: 0.75em)
      box(fill: seleccion.lighten(85%), width: 100%, "$D$4 <= $F$4"); linebreak()
      "$D$5 <= $F$5"; linebreak()
      "$D$6 <= $F$6"
    }),
    stack(spacing: 4pt, boton([Agregar], ancho: 100%), boton([Cambiar], ancho: 100%), boton([Eliminar], ancho: 100%),
      boton([Restablecer todo], ancho: 100%)))
  v(6pt)
  box(stroke: 0.8pt + naranja, inset: 3pt, radius: 2pt, casilla(true, [Convertir variables sin restricciones en no negativas]))
  v(6pt)
  fila([Método de resolución:], grid(columns: (1fr, auto), column-gutter: 8pt,
    box(stroke: 0.8pt + naranja, inset: 1pt, desplegable[Simplex LP]), boton([Opciones])))
  v(6pt)
  block(fill: white, stroke: 0.6pt + borde, inset: 6pt, width: 100%, text(size: 8pt)[
    *Método de resolución* \ Seleccione el motor GRG no lineal para problemas no lineales suavizados,
    el motor LP Simplex para problemas lineales y el motor Evolutionary para problemas no suavizados.])
  v(8pt)
  grid(columns: (1fr, auto, auto), column-gutter: 8pt,
    boton([Ayuda]), boton([Resolver], principal: true), boton([Cerrar]))
})
