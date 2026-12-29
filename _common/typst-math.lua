-- Ajustes de las fórmulas para el PDF (Typst). En HTML (MathJax) no hace nada.
--
-- * Decimales: Pandoc convierte «0{,}30» en «0\,30», y Typst trata esa coma como puntuación y deja
--   un espacio después («0, 30»). Cada número con coma decimal se escribe como texto («"0,30"»).
--   Un menos pegado al número (negativo, no resta) va dentro del texto, como signo menos.
-- * Columna de unidades de los modelos («& & [M\$/día]»): Typst no deja espacio antes de ella, y
--   la fila más larga queda pegada a su unidad. Se agrega un espacio fijo antes de la columna.
--   Lo mismo con la columna del cuantificador («& \forall»). El espacio va siempre después del
--   «&», para que las unidades queden alineadas en todas las filas.
local number = "([%d%.]*%d){,}(%d+)"

local function decimals(text)
  -- negativo al comienzo, o después de coma, dos puntos, igual, paréntesis o desigualdad
  text = text:gsub("^(%s*)%-%s*" .. number, "%1\\text{−%2,%3}")
  text = text:gsub("([%(%[{,:=<>&])(%s*)%-%s*" .. number, "%1%2\\text{−%3,%4}")
  text = text:gsub("(\\[lg]eq?)(%s*)%-%s*" .. number, "%1%2\\text{−%3,%4}")
  return (text:gsub(number, "\\text{%1,%2}"))
end

function Math(math)
  if not FORMAT:match("typst") then return nil end
  local text = decimals(math.text)
  if math.mathtype == "DisplayMath" then
    text = text:gsub("&%s*&%s*%[", "& & \\quad [")
    text = text:gsub("\\quad%s*&%s*%[\\text", "& [\\text")
    text = text:gsub("&%s*%[\\text", "& \\quad [\\text")
    text = text:gsub("&%s*\\forall", "& \\ \\ \\forall")
  end
  if text == math.text then return nil end
  math.text = text
  return math
end
