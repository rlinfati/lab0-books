# Colección de Libros de Investigación Operativa

Libros de investigación operativa (IO) en español, para estudiantes
de Ingeniería Industrial y carreras afines. Cada libro trata un tema y se publica en cuatro
formatos, todos generados desde las mismas fuentes.

**Sitio:** <https://rlinfati.github.io/lab0-books>

## Libros

| Libro | Tema | Estado |
|---|---|---|
| [*Del problema al modelo*](https://rlinfati.github.io/lab0-books/#linear-modeling) | Cómo plantear modelos de optimización lineal: de un problema real a un modelo, método gráfico, restricciones frecuentes, notación con índices, varios períodos y turnos. DOI: [10.5281/zenodo.25530174](https://doi.org/10.5281/zenodo.25530174) | En preparación |
| [*Del modelo a la solución*](https://rlinfati.github.io/lab0-books/#simplex-sensitivity) | Cómo resolver e interpretar modelos de optimización lineal: simplex primal y dual, fase 1 y fase 2, forma matricial, dualidad y sensibilidad. DOI: [10.5281/zenodo.25533122](https://doi.org/10.5281/zenodo.25533122) | En preparación |
| [*De los nodos a la solución*](https://rlinfati.github.io/lab0-books/#networks) | Modelos y algoritmos de optimización en redes. | Próximamente |
| [*De las decisiones al modelo entero*](https://rlinfati.github.io/lab0-books/#integer-programming) | Modelación entera y problemas clásicos de optimización combinatoria. | Próximamente |
| [*Del modelo entero a la solución*](https://rlinfati.github.io/lab0-books/#branch-cut-and-price) | Ramificación, cortes, generación de columnas y filas para problemas combinatorios. | Próximamente |
| [*De una solución a una mejor*](https://rlinfati.github.io/lab0-books/#metaheuristics) | Complejidad, heurísticas y metaheurísticas para problemas combinatorios. | Próximamente |

## Los cuatro lados de cada libro

| Lado | Contenido | Formato |
|---|---|---|
| **A** | Teoría: conceptos y ejemplos desarrollados paso a paso | PDF |
| **B** | Ejercicios: desarrollados, resueltos y propuestos | PDF |
| **J** | Notebooks: modelos en Julia/JuMP y Python/Pyomo, listos para ejecutar | Jupyter Notebook |
| **P** | Presentaciones: slides para clases, una presentación por capítulo | HTML (Reveal.js) |

Los PDF se descargan gratis, con verificación de correo, en <https://books.m0.cl>.

Los notebooks usan solo herramientas abiertas y se pueden ejecutar
en Google Colab o en Jupyter Notebook.

## Selecciones de presentaciones

Cree una selección del lado P de los libros.

```sh
python3 site/selection.py new /ruta/mi-seleccion
python3 site/selection.py build /ruta/mi-seleccion
```

Edite `selection.toml` para excluir contenido; todos los capítulos se incluyen por defecto.
`00-introduction.qmd` es el capítulo 0 editable; `--no-introduction` lo omite.
También se genera un workflow para GitHub Pages; `--no-github-action` lo omite.

## Autor y licencia

Rodrigo Linfati ([ORCID 0000-0002-7659-383X](https://orcid.org/0000-0002-7659-383X)). Libros, presentaciones y código se distribuyen bajo licencia
[CC BY-NC-SA 4.0](LICENSE): puede copiarlos, adaptarlos y compartirlos citando la fuente, sin
fines comerciales y con la misma licencia.

## Maintenance

- git update-ref -d HEAD && git commit -a -m Initial\ commit && git push -f
- git commit -a -m commit-$(date +'%Y-%m-%d-%H-%M-%S') && git push
- TAG=v0.$(date +'%Y.%m.%d') && git tag $TAG && git push origin $TAG
- TAG=v0.2026.12.28; git tag -d $TAG; git push origin --delete $TAG
- git fetch --tags && git tag | xargs git push origin --delete && git tag | xargs git tag -d
- git gc --prune=now && git fsck
