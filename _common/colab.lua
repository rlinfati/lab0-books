-- Lado J: arriba de cada notebook (julia/<id>.ipynb, python/<id>.ipynb) agrega el botón
-- «Abrir en Colab» y el enlace para descargar el .ipynb. Las URL siguen los patrones de
-- ../AGENTS.md («Lado J»); si cambia el repositorio o la rama, cambiar aquí (y en site/publish.py).
-- El libro sale de la ruta del notebook: <libro>/side-j/<lenguaje>/<id>.ipynb.
local REPO = "rlinfati/lab0-books"
local RAMA = "master"

function Pandoc(doc)
  local archivo = quarto.doc.input_file or ""
  local libro, lenguaje, id = archivo:match("([^/]+)/side%-j/(%a+)/([^/]+)%.ipynb$")
  if not libro then return doc end
  local colab = "https://colab.research.google.com/github/" .. REPO .. "/blob/" .. RAMA ..
      "/" .. libro .. "/side-j/" .. lenguaje .. "/" .. id .. ".ipynb"
  local html = '<p class="enlaces-notebook">' ..
      '<a href="' .. colab .. '"><img src="https://colab.research.google.com/assets/colab-badge.svg" ' ..
      'alt="Abrir en Colab" style="vertical-align: middle;"></a> ' ..
      '· <a href="' .. id .. '.ipynb" download data-noresolveinput>Descargar el notebook (.ipynb)</a> ' ..
      '· Esta página muestra el notebook con las salidas de su última ejecución.</p>'
  doc.blocks:insert(1, pandoc.RawBlock("html", html))
  return doc
end
