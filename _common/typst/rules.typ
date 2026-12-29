// Reglas comunes de los lados A y B.

// Referencias a capítulos: "Capítulo 6" (sin el punto final que agrega orange-book).
#let ref-capitulo(it) = {
  let el = it.element
  if el != none and el.func() == heading and el.level == 1 {
    let n = counter(heading).at(el.location()).first()
    let apx = state("appendix-state", none).at(el.location()) != none
    let num = if apx { numbering("A", n) } else { str(n) }
    let sup = if apx { [Apéndice] } else { it.supplement }
    link(el.location(), [#sup~#num])
  } else { it }
}

// Rótulo solo en su línea («Modelo.»): pegado al bloque que sigue (lo usa ../layout.lua).
#let rotulo-pegado(cuerpo) = context block(sticky: true, above: 0.95em, below: par.spacing, cuerpo)

// Tabla con título: el título queda pegado a las primeras filas. Una tabla baja (hasta 7,5 cm) pasa
// completa a la página siguiente si no cabe; una más alta se parte entre filas (el encabezado se
// repite), nunca dentro de una fila (`set table.cell(breakable: false)`, en _quarto.yml).
#let tabla-con-titulo(it) = {
  block(sticky: true, below: 0.65em, align(center, it.caption))
  context {
    let alto = measure(width: 6.2in, it.body).height
    block(width: 100%, breakable: alto > 7.5cm, align(center, it.body))
  }
}
