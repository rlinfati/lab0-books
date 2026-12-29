-- Lado P: el título del capítulo (primer encabezado de nivel 1 del .qmd del lado A) pasa a la
-- portada del deck (variables `capitulo` y `numero`) y se quita del cuerpo, junto con lo que
-- haya entre él y la primera slide (`##`), que en el libro es la introducción del capítulo.
-- Lado P: sobre el título de cada slide, la sección del libro en que va («8.2 · Redes y grafos»;
-- estilo .seccion en theme.scss). Si el título de la slide es el de la sección, va solo el número.
-- Quarto ya quitó del documento los bloques solo del libro (content-hidden when-profile="p"), así
-- que las secciones se leen del .qmd: son sus ## dentro de esos bloques, numeradas como en el PDF;
-- las slides son los demás ##, en orden. Una slide con el título de una sección pasa a esa sección;
-- un bloque del libro hace avanzar la sección actual a su primera sección (ver abajo). Si eso no
-- acierta, la slide dice su sección, que vale también para las siguientes:
-- ## Título de la slide {seccion="sec-capitulo-tema"}
local function archivo_actual()
  return (quarto and quarto.doc and quarto.doc.input_file) or PANDOC_STATE.input_files[1]
end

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
        local atributos = texto:match("{([^{}]*)}%s*$") or ""
        texto = texto:gsub("%s*{[^{}]*}%s*$", "")
        if oculto() and adentro() ~= "hidden" then
          -- título de un callout del libro: no es una sección
        elseif oculto() then
          local sin_numero = atributos:match("%.unnumbered") or atributos:match("^%-$")
          if not sin_numero then contador = contador + 1 end
          table.insert(actual.secciones,
            { numero = (numero and not sin_numero) and (numero .. "." .. contador) or nil, titulo = texto,
              id = atributos:match("#(sec%-[%w%-]+)") })
        elseif adentro() ~= "otro" then
          table.insert(actual.slides, { titulo = texto, seccion = atributos:match('seccion="([^"]+)"'),
            id = atributos:match("#([%w_%-]+)") })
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
  local function buscar(slide)
    for _, sec in ipairs(todas) do
      if slide.seccion then
        if sec.id == slide.seccion then return sec end
      elseif sec.titulo == slide.titulo then
        return sec
      end
    end
    if slide.seccion then
      io.stderr:write("chapter.lua: no existe la sección ", slide.seccion, " (slide «", slide.titulo, "»)\n")
    end
  end
  local function etiqueta(sec, titulo)
    if not sec then return false end
    if titulo == sec.titulo then return sec.numero or sec.titulo end
    return (sec.numero and (sec.numero .. " · ") or "") .. sec.titulo
  end
  local etiquetas, slides, usados, actual = {}, {}, {}, nil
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
      table.insert(etiquetas, etiqueta(actual, t.titulo))
      local id = t.id or pandoc.read("## " .. t.titulo, "markdown").blocks[1].identifier
      local base, sufijo = id, 0
      while usados[id] do sufijo = sufijo + 1; id = base .. "-" .. sufijo end
      usados[id] = true
      table.insert(slides, { id = id, titulo = t.titulo, seccion = actual and actual.id or "" })
    end
  end
  return etiquetas, slides, todas
end

function marcar_secciones(doc, numero)
  local etiquetas, slides = etiquetas_desde_qmd(archivo_actual(), numero)
  local excluir_secciones, excluir_slides = {}, {}
  local seleccion = doc.meta["slide-selection"]
  if seleccion then
    local f = assert(io.open(pandoc.utils.stringify(seleccion), "r"))
    local datos = pandoc.json.decode(f:read("*a")); f:close()
    for _, id in ipairs(datos.exclude_sections or {}) do excluir_secciones[id] = true end
    for _, id in ipairs(datos.exclude_slides or {}) do excluir_slides[id] = true end
  end
  local n = 0
  doc = doc:walk({ Header = function(h)
    if h.level ~= 2 then return nil end
    n = n + 1
    local etiqueta = etiquetas[n]
    local slide = slides[n]
    if seleccion and slide then
      h.attributes["selection-omit"] = (excluir_secciones[slide.seccion] or excluir_slides[slide.id]) and "yes" or "no"
    end
    h.attributes["seccion"] = nil
    if etiqueta then h.attributes["seccion-libro"] = etiqueta end
    return h
  end })
  if n ~= #etiquetas then
    if seleccion then error("La selección no coincide con las slides del documento") end
    io.stderr:write("chapter.lua: ", n, " slides y ", #etiquetas, " ## de slides en el .qmd; revise las etiquetas de sección\n")
  end
  if seleccion then
    -- Recorrer en orden, también dentro de content-visible, conservando el estado entre divs.
    local omitir = false
    local function filtrar(blocks)
      local salida = pandoc.Blocks({})
      for _, b in ipairs(blocks) do
        if b.t == "Header" and b.attributes["selection-omit"] then
          omitir = b.attributes["selection-omit"] == "yes"
          b.attributes["selection-omit"] = nil
        end
        if b.t == "Div" then
          b.content = filtrar(b.content)
          if #b.content > 0 then salida:insert(b) end
        elseif not omitir then salida:insert(b) end
      end
      return salida
    end
    doc.blocks = filtrar(doc.blocks)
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

-- En las slides las fórmulas van sin número: se quita el identificador {#eq-…} que sigue a la
-- fórmula (Quarto la numeraría con \tag). El PDF, que no usa este filtro, conserva los números.
function quitar_numeros(doc)
  return doc:walk({ Inlines = function(ins)
    local salida, cambio = pandoc.Inlines({}), false
    for _, x in ipairs(ins) do
      local n = #salida
      if x.t == "Str" and x.text:match("^{#eq%-[%w%-]+}$") and n > 0 then
        local espacio = salida[n].t == "Space" or salida[n].t == "SoftBreak"
        local formula = salida[espacio and n - 1 or n]
        if formula and formula.t == "Math" and formula.mathtype == "DisplayMath" then
          if espacio then salida:remove(n) end
          cambio = true
          goto siguiente
        end
      end
      salida:insert(x)
      ::siguiente::
    end
    if cambio then return salida end
  end })
end

function Pandoc(doc)
  if doc.meta["slide-catalog"] then
    local archivo = archivo_actual()
    local numero = archivo:match("(%d%d)%-[^/]*%.qmd$")
    local _, slides, secciones = etiquetas_desde_qmd(archivo, numero and tostring(tonumber(numero)))
    return pandoc.Pandoc({ pandoc.Plain({ pandoc.Str(pandoc.json.encode({slides = slides, sections = secciones})) }) })
  end
  doc = quitar_numeros(doc)
  local inicio = nil
  for i, b in ipairs(doc.blocks) do
    if b.t == "Header" and b.level == 1 then
      doc.meta.capitulo = pandoc.MetaInlines(b.content)
      local archivo = archivo_actual() or ""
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
