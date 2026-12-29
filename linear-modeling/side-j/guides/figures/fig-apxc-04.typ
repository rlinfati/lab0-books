// fig-apxc-04: informe de respuestas del ejemplo de escritorios y estantes.
// Esquema dibujado con código (no es una captura). Valores calculados con JuMP + HiGHS
// (notebook ej-03-escritorios): z = 1.000, x = (10, 20), holguras 0, 0 y 10.
#import "excel-ui.typ": *
#show: esquema

#let destacada = naranja.lighten(80%)
#let informe(titulo, columnas, encabezados, filas, resaltar: ()) = {
  text(weight: "bold", titulo)
  v(2pt)
  table(columns: columnas, stroke: (x, y) => if y == 0 { (bottom: 0.8pt + azul) } else { (bottom: 0.3pt + borde) },
    inset: (x: 5pt, y: 3pt),
    align: (x, y) => if x <= 1 { left } else { right },
    fill: (x, y) => if y > 0 and x in resaltar { destacada } else { none },
    ..encabezados.map(h => text(weight: "bold", size: 8.5pt, h)),
    ..filas.flatten())
  v(6pt)
}

#block(width: 15.8cm, stroke: 0.6pt + borde, inset: 9pt, fill: white, {
  text(size: 11pt, weight: "bold", fill: azul)[Informe de respuestas]
  v(4pt)
  informe([Celda objetivo (Máx)], (1.3cm, 4.4cm, 2.3cm, 2.3cm),
    ([Celda], [Nombre], [Valor original], [Valor final]),
    (([\$B\$10], [Utilidad total Escritorios], [0], [1.000]),))
  informe([Celdas de variables], (1.3cm, 4.4cm, 2.3cm, 2.3cm, 2cm),
    ([Celda], [Nombre], [Valor original], [Valor final], [Entero]),
    (([\$B\$8], [Muebles Escritorios], [0], [10], [Continua]),
     ([\$C\$8], [Muebles Estantes], [0], [20], [Continua])))
  informe([Restricciones], (1.3cm, 2.6cm, 2.3cm, 3.4cm, 2.6cm, 1.6cm),
    ([Celda], [Nombre], [Valor de la celda], [Fórmula], [Estado], [Holgura]),
    (([\$D\$4], [Corte Uso], [40], [\$D\$4<=\$F\$4], [Vinculante], [0]),
     ([\$D\$5], [Armado Uso], [50], [\$D\$5<=\$F\$5], [Vinculante], [0]),
     ([\$D\$6], [Tableros Uso], [70], [\$D\$6<=\$F\$6], [No vinculante], [10])),
    resaltar: (4, 5))
})
