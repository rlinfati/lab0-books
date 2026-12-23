# Cuadernos de Investigación Operativa

Serie de libros de investigación operativa (IO) en español, para estudiantes
de Ingeniería Industrial y carreras afines. Cada libro trata un tema y se publica en cuatro
formatos, todos generados desde las mismas fuentes.

**Sitio:** <https://rlinfati.github.io/lab0-books>

## Libros

| Libro | Tema | Estado |
|---|---|---|
| [*Del problema al modelo*](linear-modeling/) | Cómo plantear modelos de optimización lineal: de un problema real a un modelo, método gráfico, restricciones frecuentes, notación con índices, varios períodos y turnos. DOI: [10.5281/zenodo.25530174](https://doi.org/10.5281/zenodo.25530174) | En preparación |
| [*Del modelo a la solución*](simplex-sensitivity/) | Cómo resolver e interpretar modelos de optimización lineal: simplex primal y dual, fase 1 y fase 2, forma matricial, dualidad y sensibilidad. DOI: [10.5281/zenodo.25533122](https://doi.org/10.5281/zenodo.25533122) | En preparación |

## Los cuatro lados de cada libro

| Lado | Contenido | Formato |
|---|---|---|
| **A** | Teoría: conceptos y ejemplos | PDF |
| **B** | Ejercicios: desarrollados, resueltos y propuestos | PDF |
| **P** | Presentaciones, una por capítulo | HTML (Reveal.js) |
| **J** | Código en Julia/JuMP y Python/Pyomo | Jupyter Notebooks |

Los notebooks usan solo herramientas abiertas (HiGHS como solver por defecto) y se pueden ejecutar
en Google Colab o en Jupyter Notebook.

## Autor y licencia

Rodrigo Linfati ([ORCID 0000-0002-7659-383X](https://orcid.org/0000-0002-7659-383X)). Libros, presentaciones y código se distribuyen bajo licencia
[CC BY-NC-SA 4.0](LICENSE): puede copiarlos, adaptarlos y compartirlos citando la fuente, sin
fines comerciales y con la misma licencia.

## Maintenance

- git update-ref -d HEAD && git commit -a -m Initial\ commit && git push -f
- git commit -a -m commit-$(date +'%Y-%m-%d-%H-%M-%S') && git push
- git gc --prune=now && git fsck
