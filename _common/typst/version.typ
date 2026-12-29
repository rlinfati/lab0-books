// Versión que muestran los PDF (portada, portada interior y créditos).
// Por omisión, la fecha de compilación. site/publish.py reemplaza este archivo solo en su copia de
// compilación: fecha y commit en GitHub (master), número de versión en un release (etiqueta).
#let version = datetime.today().display("[day]-[month]-[year]")
#let es-fecha = true
#let frase-version = "Versión del " + version
