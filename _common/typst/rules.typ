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
