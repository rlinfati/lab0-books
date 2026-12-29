"""Tag a version and print the text of the Zenodo record of one book, ready to copy field by field.

Usage (from the repository root):

    python3 site/zenodo.py <book directory> [v<version>]
    python3 site/zenodo.py simplex-sensitivity v0.2026.12.31

Everything comes from the sources: title and subtitle from publish.BOOKS; back-cover text, DOI and
subjects from `<book>/_typst/book.typ`; chapters from `<book>/chapters/`. The paragraph about access
depends on publish.DOWNLOADS_OPEN. The record is created and edited by hand.

With a version, the tag v<version> is created on the current commit and pushed to origin, which
starts quarto-release.yml. The tag is for the whole series: if it is already on origin (second
book), nothing changes. Uncommitted changes stop it. Without a version, it only prints. The
messages about the tag go to stderr, so the text can be piped (| pbcopy).
"""
import re
import subprocess
import sys

import publish

WEBSITE = "https://rlinfati.github.io/lab0-books"


def chapters(book):
    """Chapter titles: the first level-1 heading of each side A file."""
    titles = []
    for file in sorted((publish.ROOT / book["directory"] / "chapters").glob("[0-9][0-9]-*-a.qmd")):
        heading = re.search(r"^# (.+?)(?:\s*\{[^{}]*\})?$", file.read_text(encoding="utf-8"), re.M)
        if not heading:
            raise SystemExit(f"No chapter title in {file}")
        titles.append(heading.group(1))
    return titles


def git(*arguments):
    """Run git in the repository and return its output; stop if it fails."""
    result = subprocess.run(["git", *arguments], cwd=publish.ROOT, capture_output=True, text=True)
    if result.returncode:
        raise SystemExit(f"git {' '.join(arguments)}\n{result.stderr.strip()}")
    return result.stdout.strip()


def push_tag(tag):
    """Create the tag on the current commit and push it, unless origin already has it."""
    if git("ls-remote", "--tags", "origin", f"refs/tags/{tag}"):
        print(f"» {tag} is already on origin: not changed", file=sys.stderr)
        return
    if git("tag", "--list", tag):
        if git("rev-parse", f"{tag}^{{commit}}") != git("rev-parse", "HEAD"):
            raise SystemExit(f"{tag} exists here on another commit and is not on origin: delete it (git tag -d {tag})")
    else:
        changes = git("status", "--porcelain")
        if changes:
            raise SystemExit(f"Uncommitted changes, {tag} not created:\n{changes}")
        git("tag", tag)
    git("push", "origin", f"refs/tags/{tag}")
    print(f"» {tag} pushed to origin, commit {git('rev-parse', '--short', 'HEAD')}", file=sys.stderr)


def main():
    books = {book["directory"]: book for book in publish.BOOKS}
    arguments = sys.argv[1:]
    book = books.get(arguments[0].rstrip("/")) if arguments else None
    if not book or len(arguments) > 2 or (len(arguments) == 2 and not re.fullmatch(r"v\d[\w.-]*", arguments[1])):
        raise SystemExit(f"{__doc__}\nBooks: {', '.join(books)}")
    version = arguments[1][1:] if len(arguments) == 2 else "(la de la etiqueta, sin la «v»)"

    source = (publish.ROOT / book["directory"] / "_typst" / "book.typ").read_text(encoding="utf-8")
    doi = re.search(r'^#let doi = "([^"]+)"', source, re.M)
    subjects = re.search(r"^#let materias = \((.*?)\)$", source, re.S | re.M)
    if not subjects:
        raise SystemExit(f"No `#let materias = (...)` in {book['directory']}/_typst/book.typ")
    contents = " ".join(f"{number}. {title}" + ("" if title.endswith("?") else ".")
                        for number, title in enumerate(chapters(book), 1))
    if publish.DOWNLOADS_OPEN:
        access = (f"Los archivos de esta ficha están restringidos solo porque los PDF se entregan desde "
                  f"{publish.DOWNLOADS}. La descarga no tiene costo: se verifica un correo electrónico, que "
                  "queda escrito al pie de las páginas junto con la dirección IP y la fecha de descarga. Desde fuera de las redes autorizadas, el correo debe "
                  "ser de una institución autorizada o estar en la lista de acceso.")
    else:
        access = ("Los archivos de esta ficha están restringidos. Los PDF estarán disponibles gratis, con "
                  f"verificación de correo, en {publish.DOWNLOADS}.")

    if len(arguments) == 2:
        push_tag(arguments[1])
    print(f"""DOI
{doi.group(1) if doi else "(por asignar)"}

TIPO
Publication / Book

TÍTULO
{book["title"]}: {book["subtitle"]}

AUTOR
Linfati, Rodrigo (ORCID 0000-0002-7659-383X; sin afiliación)

DESCRIPCIÓN
{publish.back_cover(book)}

Contenido. {contents}

Formatos. Lado A · Teoría: conceptos y ejemplos desarrollados paso a paso (PDF). Lado B · Ejercicios: desarrollados, resueltos y propuestos (PDF). Lado J · Notebooks: modelos en Julia/JuMP y Python/Pyomo, listos para ejecutar. Lado P · Presentaciones: slides para clases, una presentación por capítulo. Los lados J y P son de acceso abierto en {WEBSITE}.

Acceso gratuito. {access}

Licencia. CC BY-NC-SA 4.0: puede copiar, adaptar y compartir la obra citando la fuente, sin fines comerciales y con la misma licencia.

LICENCIA
Creative Commons Attribution Non Commercial Share Alike 4.0 International

PALABRAS CLAVE
{chr(10).join(re.findall(r'"([^"]+)"', subjects.group(1)))}

IDIOMA
Spanish

VERSIÓN
{version}

TRABAJOS RELACIONADOS (Related works)
1. Relation: Is supplemented by
   Identifier: {WEBSITE}
   Scheme: URL
   Resource type: Lesson
2. Relation: Is supplemented by
   Identifier: {WEBSITE}/{book["directory"]}/side-j/
   Scheme: URL
   Resource type: Software / Computational notebook

VISIBILIDAD
Ficha pública, archivos restringidos""")


if __name__ == "__main__":
    main()
