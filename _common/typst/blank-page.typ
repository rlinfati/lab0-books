// Salto a la próxima página física impar ("odd") o par ("even"), como en un libro impreso. Si para
// eso queda una página vacía, lleva un aviso (y ni encabezado ni número). La página se agrega solo
// cuando hace falta: así el número impreso impar cae siempre en una página física impar.
#let salto-a-pagina(paridad) = {
  set page(header: none, footer: none, background: align(center + horizon,
    text(style: "italic", fill: luma(90))[Esta página se dejó en blanco intencionalmente.]))
  pagebreak(weak: true, to: paridad)
}
