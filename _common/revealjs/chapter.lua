-- Lado P: el título del capítulo (primer encabezado de nivel 1 del .qmd del lado A) pasa a la
-- portada del deck (variables `capitulo` y `numero`) y se quita del cuerpo, junto con lo que
-- haya entre él y la primera slide (`##`), que en el libro es la introducción del capítulo.
-- Lado P: sobre el título de cada slide, la sección del libro en que va («8.2 · Redes y grafos»;
-- estilo .seccion en theme.scss). Si el título de la slide es el de la sección, va solo el número.
-- Quarto ya quitó del documento los bloques solo del libro (content-hidden when-profile="p"), así
-- que las secciones se leen del .qmd: son sus ## dentro de esos bloques, numeradas como en el PDF;
-- las slides son los demás ##, en orden. Una slide con el título de una sección pasa a esa sección;
-- un bloque del libro hace avanzar la sección actual a su primera sección (ver abajo).
local function etiquetas_desde_qmd(archivo, numero)
  local f = archivo and io.open(archivo, "r")
  if not f then return {} end
  local pila, contador = {}, 0
  local grupos = {}            -- { secciones = {...}, slides = {títulos} }, en orden
  local actual = { secciones = {}, slides = {} }
  -- Una sección es un ## directamente en un bloque del libro (no el título de un callout);
  -- una slide, un ## fuera de los bloques del libro y fuera de otros bloques (callouts, columnas).
  local function oculto()
    for _, p in ipairs(pila) do if p == "hidden" then return true end end
    return false
  end
  local function adentro() return pila[#pila] end
  for linea in f:lines() do
    if linea:match('^:::+%s*{%.content%-hidden when%-profile="p"}') then
      if #actual.slides > 0 or #actual.secciones > 0 then
        if #actual.slides > 0 then table.insert(grupos, actual); actual = { secciones = {}, slides = {} } end
      end
      table.insert(pila, "hidden")
    elseif linea:match('^:::+%s*{%.content%-visible when%-profile="p"}') then
      table.insert(pila, "visible")
    elseif linea:match("^:::+%s*{") then
      table.insert(pila, "otro")
    elseif linea:match("^:::+%s*$") then
      table.remove(pila)
    else
      local texto = linea:match("^## (.+)$")
      if texto then
        local atributos = texto:match("{(.-)}%s*$") or ""
        texto = texto:gsub("%s*{.-}%s*$", "")
        if oculto() and adentro() ~= "hidden" then
          -- título de un callout del libro: no es una sección
        elseif oculto() then
          local sin_numero = atributos:match("%.unnumbered") or atributos:match("^%-$")
          if not sin_numero then contador = contador + 1 end
          table.insert(actual.secciones,
            { numero = (numero and not sin_numero) and (numero .. "." .. contador) or nil, titulo = texto })
        elseif adentro() ~= "otro" then
          table.insert(actual.slides, texto)
        end
      end
    end
  end
  f:close()
  table.insert(grupos, actual)

  -- Todas las secciones, en orden (para buscar el título de una slide en todo el capítulo)
  local todas = {}
  for _, g in ipairs(grupos) do
    for _, sec in ipairs(g.secciones) do sec.orden = #todas + 1; table.insert(todas, sec) end
  end
  local function buscar(titulo)
    for _, sec in ipairs(todas) do if sec.titulo == titulo then return sec end end
  end
  local function etiqueta(sec, titulo)
    if not sec then return false end
    if titulo == sec.titulo then return sec.numero or sec.titulo end
    return (sec.numero and (sec.numero .. " · ") or "") .. sec.titulo
  end
  local etiquetas, actual = {}, nil
  for _, g in ipairs(grupos) do
    -- Un bloque del libro hace avanzar la sección (nunca retroceder), salvo que la primera slide
    -- del grupo con el título de una sección sea la del propio bloque: las anteriores son una
    -- introducción y quedan con la sección que había.
    local primera = g.secciones[1]
    if primera and (not actual or primera.orden > actual.orden) then
      local coincide = nil
      for _, t in ipairs(g.slides) do
        coincide = buscar(t)
        if coincide then break end
      end
      if coincide ~= primera then actual = primera end
    end
    for _, t in ipairs(g.slides) do
      actual = buscar(t) or actual
      table.insert(etiquetas, etiqueta(actual, t))
    end
  end
  return etiquetas
end

function marcar_secciones(doc, numero)
  local etiquetas = etiquetas_desde_qmd(quarto.doc.input_file, numero)
  local n = 0
  doc = doc:walk({ Header = function(h)
    if h.level ~= 2 then return nil end
    n = n + 1
    local etiqueta = etiquetas[n]
    if etiqueta then h.attributes["seccion-libro"] = etiqueta; return h end
  end })
  if n ~= #etiquetas then
    io.stderr:write("chapter.lua: ", n, " slides y ", #etiquetas, " ## de slides en el .qmd; revise las etiquetas de sección\n")
  end
  return doc:walk({ Blocks = function(blocks)
    local salida = pandoc.Blocks({})
    for _, b in ipairs(blocks) do
      salida:insert(b)
      if b.t == "Header" and b.attributes["seccion-libro"] then
        local texto = b.attributes["seccion-libro"]
        b.attributes["seccion-libro"] = nil
        local md = pandoc.read(texto, "markdown").blocks
        local contenido = (md[1] and md[1].content) or { pandoc.Str(texto) }
        salida:insert(pandoc.Div({ pandoc.Plain(contenido) }, { class = "seccion" }))
      end
    end
    return salida
  end })
end

function Pandoc(doc)
  local inicio = nil
  for i, b in ipairs(doc.blocks) do
    if b.t == "Header" and b.level == 1 then
      doc.meta.capitulo = pandoc.MetaInlines(b.content)
      local archivo = quarto.doc.input_file or ""
      local nn = archivo:match("(%d%d)%-[^/]*%.qmd$")
      if nn then doc.meta.numero = tostring(tonumber(nn)) end
      inicio = i
      break
    end
  end
  if inicio == nil then return doc end
  local fin = #doc.blocks + 1
  for i = inicio + 1, #doc.blocks do
    local b = doc.blocks[i]
    if b.t == "Header" and b.level <= 2 then fin = i; break end
    -- una slide puede venir dentro de un bloque content-visible: buscar un ## adentro
    local tiene = false
    if b.t == "Div" then
      b:walk({ Header = function(h) if h.level == 2 then tiene = true end end })
    end
    if tiene then fin = i; break end
  end
  for _ = inicio, fin - 1 do doc.blocks:remove(inicio) end
  return marcar_secciones(doc, doc.meta.numero and pandoc.utils.stringify(doc.meta.numero) or nil)
end
