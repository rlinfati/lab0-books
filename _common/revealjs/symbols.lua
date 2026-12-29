-- Lado P: ✓ no existe en Liberation Sans; el navegador lo tomaría de una fuente del sistema.
-- Se reemplaza por un dibujo SVG en línea (color del texto), como hace _typst/typst-show.typ en el PDF.
local CHECK = '<svg class="simbolo-check" viewBox="0 0 75 65" width="0.75em" height="0.65em" ' ..
  'aria-label="✓" role="img"><path d="M8 35 L28 60 L68 2" fill="none" stroke="currentColor" ' ..
  'stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/></svg>'

function Str(el)
  if not el.text:find("✓", 1, true) then return nil end
  local partes = {}
  local resto = el.text
  while true do
    local i, j = resto:find("✓", 1, true)
    if not i then break end
    if i > 1 then table.insert(partes, pandoc.Str(resto:sub(1, i - 1))) end
    table.insert(partes, pandoc.RawInline("html", CHECK))
    resto = resto:sub(j + 1)
  end
  if #resto > 0 then table.insert(partes, pandoc.Str(resto)) end
  return partes
end
