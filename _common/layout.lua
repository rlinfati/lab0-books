-- Detalles de composición que evitan cortes feos entre líneas y entre páginas.
--
-- * Porcentajes: el espacio entre un número y su «%» no se corta («50 %»), en todos los lados.
-- * Rótulos («**Modelo.**», «**a) Solución.**») solos en su párrafo: en el PDF (Typst) van en un
--   bloque pegado a lo que sigue, para que no queden al final de una página.
local stringify = pandoc.utils.stringify

function Inlines(inlines)
  for i = 2, #inlines - 1 do
    local before, after = inlines[i - 1], inlines[i + 1]
    if (inlines[i].t == "Space" or inlines[i].t == "SoftBreak")
        and after.t == "Str" and after.text:match("^%%")
        and ((before.t == "Str" and before.text:match("%d$")) or before.t == "Math") then
      inlines[i] = pandoc.Str("\u{00A0}")
    end
  end
  return inlines
end

function Para(para)
  if not FORMAT:match("typst") then return nil end
  if #para.content ~= 1 or para.content[1].t ~= "Strong" then return nil end
  local text = stringify(para)
  if #text > 60 or not text:match("[%.:]$") then return nil end
  return {
    pandoc.RawBlock("typst", "#rotulo-pegado["),
    pandoc.Plain(para.content),
    pandoc.RawBlock("typst", "]"),
  }
end
