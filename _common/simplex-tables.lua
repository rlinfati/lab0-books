-- Tablas simplex: las que llevan la clase .simplex en su título (`: Título. {#tbl-x .simplex}`).
--
-- * Una línea bajo la fila z (la primera fila después del encabezado).
-- * Dos líneas verticales: después de la columna de la base y antes del lado derecho.
-- * Pivote (opcional): `entra="x_1" sale="h_1"` en el título pinta de naranja claro la columna
--   de la variable que entra y la fila de la que sale (sin el encabezado), y el pivote, su cruce,
--   de un naranja más fuerte. Los nombres se comparan con el texto de la celda, sin los «$».
-- * En el PDF (Typst), la tabla no se corta entre páginas: va en un bloque que no se parte
--   (breakable: false), y el libro no parte la figura que lo contiene (regla en _quarto.yml).
--
-- Quarto pasa la clase del título al flotante (FloatRefTarget), no a la tabla; por eso el filtro
-- busca el flotante y modifica la tabla que contiene. En el PDF (Typst) las líneas son el atributo
-- typst:stroke de la tabla; en HTML, la clase «simplex» de la tabla (estilo en el CSS del lado P).

local stringify = pandoc.utils.stringify
local suave, fuerte = "#D76A35", "#D76A35"   -- naranja de la colección

local function clean(text)
  return (text:gsub("%$", ""):gsub("%s+", ""))
end

-- Índices (desde 1) de la columna de `entra` y de la fila del cuerpo de `sale`
local function pivot_position(tbl, entra, sale)
  local col, row
  for i, cell in ipairs(tbl.head.rows[1].cells) do
    if clean(stringify(cell.contents)) == clean(entra) then col = i end
  end
  local r = 0
  for _, body in ipairs(tbl.bodies) do
    for _, brow in ipairs(body.body) do
      r = r + 1
      if clean(stringify(brow.cells[1].contents)) == clean(sale) then row = r end
    end
  end
  return col, row
end

local function mark_pivot(tbl, entra, sale)
  local col, row = pivot_position(tbl, entra, sale)
  if not col or not row then
    io.stderr:write("simplex-tables.lua: no se encontró entra=" .. entra .. " o sale=" .. sale .. "\n")
    return tbl
  end
  if FORMAT:match("typst") then
    -- Typst cuenta desde 0 y el encabezado es la fila 0
    tbl.attributes["typst:fill"] = string.format(
      '(x, y) => if y == 0 { none } else if x == %d and y == %d { rgb("%s").lighten(45%%) } '
        .. 'else if x == %d or y == %d { rgb("%s").lighten(82%%) } else { none }',
      col - 1, row, fuerte, col - 1, row, suave)
  else
    local r = 0
    for _, body in ipairs(tbl.bodies) do
      for _, brow in ipairs(body.body) do
        r = r + 1
        for i, cell in ipairs(brow.cells) do
          local alpha = (i == col and r == row) and "0.45" or ((i == col or r == row) and "0.16" or nil)
          if alpha then
            cell.attributes["style"] = "background-color: rgba(215, 106, 53, " .. alpha .. ");"
          end
        end
      end
    end
  end
  return tbl
end

local function lines(tbl)
  if FORMAT:match("typst") then
    tbl.attributes["typst:stroke"] = string.format(
      "(x, y) => (left: if x == 1 or x == %d { 0.6pt } else { none }, "
        .. "top: if y == 2 { 1pt + black } else { none })", #tbl.colspecs - 1)
  else
    tbl.classes:insert("simplex")
  end
  return tbl
end

function FloatRefTarget(float)
  if not float.classes:includes("simplex") then return nil end
  local entra, sale = float.attributes["entra"], float.attributes["sale"]
  local function style(tbl)
    tbl = lines(tbl)
    if entra and sale then tbl = mark_pivot(tbl, entra, sale) end
    return tbl
  end
  if float.content.t == "Table" then
    float.content = style(float.content)
  else
    float.content = pandoc.Blocks(float.content):walk({ Table = style })
  end
  if FORMAT:match("typst") then
    -- La tabla va dentro de un bloque que no se parte. Para que tampoco se separe de su título,
    -- el libro agrega en _quarto.yml una regla que no parte las figuras que lo contienen.
    float.content = pandoc.Blocks({
      pandoc.RawBlock("typst", "#block(breakable: false)["),
      float.content,
      pandoc.RawBlock("typst", "]"),
    })
  end
  return float
end

