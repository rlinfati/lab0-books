-- Formato común de las tablas de la colección (PDF con Typst y slides en HTML).
--
-- * Columna numérica (todas sus celdas son números, «—» o vacías): a la derecha, con la coma
--   decimal alineada. A cada número con menos decimales que el máximo de la columna se le agrega
--   un relleno invisible («,0…»), del mismo ancho que lo que le falta.
-- * Columna de texto: centrada.
-- * Encabezado: centrado; lo que va al final entre paréntesis o corchetes (unidades, límites) pasa
--   a una segunda línea y no se corta por dentro.
-- * Ancho de columnas según su contenido (no repartido en partes iguales). Las palabras con «/»
--   (unidades como «tableros/semana») no se cortan en la barra ni se separan del número anterior.
-- * Marca: [texto]{.alerta} va en naranja y negrita, en el PDF y en las slides (en estas, por el
--   tema); sirve, por ejemplo, para marcar valores dentro de una tabla.

local stringify = pandoc.utils.stringify

-- Texto de una celda, sin espacios de borde; en matemática, «0{,}3» se lee «0,3».
local function cell_text(cell)
  local text = stringify(cell.contents):gsub("{,}", ","):gsub("\\,", "")
  return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function is_empty(text)
  return text == "" or text == "—" or text == "-" or text == "–"
end

-- Número escrito como en la serie: signo opcional, miles con punto, decimales con coma.
local function decimals(text)
  local body = text:gsub("^[−%-+≈]", "")
  local integer, fraction = body:match("^([%d%.]+),(%d+)$")
  if not integer then
    integer = body:match("^([%d%.]+)$")
  end
  if not integer then return nil end
  if not (integer:match("^%d+$") or integer:match("^%d%d?%d?%.%d%d%d[%.%d]*$")) then return nil end
  if integer:find("%.") and not integer:match("^%d%d?%d?(%.%d%d%d)+$") then return nil end
  return fraction and #fraction or 0
end

-- Relleno invisible que ocupa el ancho de los decimales que faltan
local function padding(missing, with_comma)
  local text = (with_comma and "," or "") .. string.rep("0", missing)
  if FORMAT:match("typst") then
    return pandoc.RawInline("typst", "#hide[" .. text .. "]")
  elseif FORMAT:match("html") or FORMAT:match("revealjs") then
    return pandoc.RawInline("html", '<span style="visibility:hidden">' .. text .. "</span>")
  end
  return nil
end

local function append_inline(cell, inline)
  local blocks = cell.contents
  local last = blocks[#blocks]
  if last and (last.t == "Plain" or last.t == "Para") then
    last.content:insert(inline)
  end
end

-- Encabezado: salto de línea antes de un paréntesis o corchete final («Corte (≤ 40)»)
local function break_header(cell)
  for _, block in ipairs(cell.contents) do
    if block.t == "Plain" or block.t == "Para" then
      local inlines = block.content
      for i = #inlines, 2, -1 do
        local item = inlines[i]
        if item.t == "Str" and (item.text:match("^%(") or item.text:match("^%[")) and inlines[i - 1].t == "Space" then
          -- solo si el paréntesis o corchete cierra al final de la celda
          local rest = stringify(pandoc.Inlines({ table.unpack(inlines, i) }))
          if rest:match("[%)%]]$") then
            inlines[i - 1] = pandoc.LineBreak()
            -- la unidad o el límite no se corta por dentro (por ejemplo, en «M$/semana»)
            if FORMAT:match("typst") then
              inlines:insert(i, pandoc.RawInline("typst", "#box["))
              inlines:insert(pandoc.RawInline("typst", "]"))
            elseif FORMAT:match("html") or FORMAT:match("revealjs") then
              inlines:insert(i, pandoc.RawInline("html", '<span style="white-space:nowrap">'))
              inlines:insert(pandoc.RawInline("html", "</span>"))
            end
          end
          break
        end
      end
    end
  end
end

-- Palabras con «/» sin corte en la barra (en el PDF; en HTML el navegador no corta ahí)
local function keep_units(cell)
  if not FORMAT:match("typst") then return end
  cell.contents = cell.contents:walk({
    -- espacio entre un número y su unidad: sin corte («70 tableros/semana»)
    Inlines = function(inlines)
      for i = 2, #inlines - 1 do
        local before, after = inlines[i - 1], inlines[i + 1]
        if inlines[i].t == "Space" and before.t == "Str" and before.text:match("%d$")
            and after.t == "Str" and after.text:find("/") then
          inlines[i] = pandoc.Str("\u{00A0}")
        end
      end
      return inlines
    end,
  })
  cell.contents = cell.contents:walk({
    Str = function(str)
      if str.text:find("/") then
        return { pandoc.RawInline("typst", "#box["), str, pandoc.RawInline("typst", "]") }
      end
    end,
  })
end

local function body_rows(tbl)
  local rows = {}
  for _, body in ipairs(tbl.bodies) do
    for _, row in ipairs(body.body) do table.insert(rows, row) end
  end
  return rows
end

function Table(tbl)
  -- Una sola vez por tabla, aunque el filtro aparezca en dos listas de filtros
  if tbl.attr.attributes["tables-lua"] then return nil end
  tbl.attr.attributes["tables-lua"] = "1"
  local rows = body_rows(tbl)
  local ncols = #tbl.colspecs
  for col = 1, ncols do
    local numeric, maxdec, count = true, 0, 0
    for _, row in ipairs(rows) do
      local cell = row.cells[col]
      if cell and cell.col_span == 1 then
        local text = cell_text(cell)
        if not is_empty(text) then
          local d = decimals(text)
          if d == nil then numeric = false break end
          count = count + 1
          if d > maxdec then maxdec = d end
        end
      end
    end
    numeric = numeric and count > 0
    tbl.colspecs[col][1] = numeric and pandoc.AlignRight or pandoc.AlignCenter
    tbl.colspecs[col][2] = pandoc.ColWidthDefault
    if numeric and maxdec > 0 then
      for _, row in ipairs(rows) do
        local cell = row.cells[col]
        if cell and cell.col_span == 1 then
          local text = cell_text(cell)
          if not is_empty(text) then
            local d = decimals(text)
            local pad = padding(maxdec - d, d == 0)
            if pad and d < maxdec then append_inline(cell, pad) end
          end
        end
      end
    end
  end
  for _, row in ipairs(rows) do
    for _, cell in ipairs(row.cells) do keep_units(cell) end
  end
  -- Encabezado centrado, con la unidad o el límite en una segunda línea
  for _, row in ipairs(tbl.head.rows) do
    for _, cell in ipairs(row.cells) do
      cell.alignment = pandoc.AlignCenter
      break_header(cell)
      keep_units(cell)
    end
  end
  return tbl
end

-- Marca [texto]{.alerta}: en el PDF, naranja y negrita (el color de la colección); en HTML la pinta el tema
function Span(span)
  if not span.classes:includes("alerta") or not FORMAT:match("typst") then return nil end
  local out = pandoc.Inlines({ pandoc.RawInline("typst", '#text(fill: rgb("#D76A35"), weight: "bold")[') })
  out:extend(span.content)
  out:insert(pandoc.RawInline("typst", "]"))
  return out
end
