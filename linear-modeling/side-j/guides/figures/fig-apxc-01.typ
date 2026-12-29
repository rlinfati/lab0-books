// fig-apxc-01: activar el complemento Solver (Windows) y el botón Solver en la pestaña Datos.
// Esquema dibujado con código (no es una captura).
#import "excel-ui.typ": *
#show: esquema

#let marca(n) = box(baseline: 2pt, circle(radius: 6pt, fill: naranja, align(center + horizon, text(fill: white, weight: "bold", size: 8pt, str(n)))))

#grid(columns: 2, column-gutter: 14pt, align: top,
  ventana("Complementos", ancho: 8.6cm, {
    [Complementos disponibles:]
    v(3pt)
    grid(columns: (1fr, auto), column-gutter: 8pt,
      block(width: 100%, stroke: 0.6pt + borde, fill: white, inset: 6pt, {
        set par(leading: 0.9em)
        casilla(false, [Herramientas para análisis]); linebreak()
        casilla(false, [Herramientas para análisis - VBA]); linebreak()
        box(fill: seleccion.lighten(85%), outset: (x: 3pt, y: 2pt), casilla(true, strong[Solver])); h(4pt); marca(1)
      }),
      stack(spacing: 5pt, boton([Aceptar], principal: true, ancho: 2.6cm), boton([Cancelar], ancho: 2.6cm),
        boton([Examinar...], ancho: 2.6cm), boton([Automatización...], ancho: 2.6cm)))
    v(6pt)
    block(fill: white, stroke: 0.6pt + borde, inset: 5pt, width: 100%, text(size: 8pt, fill: gris)[
      *Solver* \ Herramienta para optimización y resolución de ecuaciones])
  }),
  {
    text(weight: "bold", fill: azul)[Después: pestaña Datos, grupo Análisis]
    v(4pt)
    block(width: 8cm, stroke: 0.8pt + borde, radius: 4pt, clip: true, {
      block(width: 100%, fill: rgb("#217346"), inset: (x: 6pt, y: 4pt), below: 0pt,
        text(fill: white, size: 8.5pt)[Libro1 - Excel])
      block(width: 100%, fill: white, inset: (x: 6pt, y: 4pt), below: 0pt, {
        for (i, t) in ("Archivo", "Inicio", "Insertar", "Fórmulas", "Datos", "Revisar").enumerate() {
          if t == "Datos" {
            box(inset: (x: 3pt, y: 2pt), stroke: (bottom: 1.6pt + rgb("#217346")), text(weight: "bold", fill: rgb("#217346"), t))
          } else { box(inset: (x: 3pt, y: 2pt), t) }
          h(0pt)
        }
      })
      line(length: 100%, stroke: 0.5pt + borde)
      block(width: 100%, fill: fondo-ventana, inset: 6pt, above: 0pt,
        grid(columns: (1fr, 1fr, auto), column-gutter: 6pt, align: bottom,
          block(stroke: (right: 0.5pt + borde), inset: (right: 6pt), align(center, text(fill: gris)[Ordenar \ y filtrar])),
          block(stroke: (right: 0.5pt + borde), inset: (right: 6pt), align(center, text(fill: gris)[Herramientas \ de datos])),
          align(center, {
            box(stroke: 0.8pt + naranja, radius: 3pt, inset: 5pt, fill: white, stack(spacing: 3pt,
              align(center, box(width: 16pt, height: 12pt, {
                place(line(start: (0pt, 12pt), end: (8pt, 3pt), stroke: 1.2pt + seleccion))
                place(line(start: (8pt, 3pt), end: (16pt, 9pt), stroke: 1.2pt + seleccion))
                place(dx: 6pt, dy: 1pt, circle(radius: 2pt, fill: naranja))
              })),
              text(weight: "bold")[Solver]))
            h(3pt); marca(2)
            v(2pt)
            text(size: 8pt, fill: gris)[Análisis]
          })))
    })
    v(8pt)
    set text(size: 8.5pt)
    grid(columns: (auto, 1fr), column-gutter: 5pt, row-gutter: 5pt,
      marca(1), [Archivo → Opciones → Complementos → Administrar: Complementos de Excel → Ir. Marque *Solver* y acepte.],
      marca(2), [El botón *Solver* aparece al final de la pestaña *Datos*.])
  })
