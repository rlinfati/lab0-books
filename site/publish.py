"""Build the series website in `_publish/`, ready for GitHub Pages: homepage and sides P and J.

The PDF of sides A and B are not here: site/release.py builds them and the download service
(_books_m0_cl/, DOWNLOADS below) delivers them.

Usage (from the repository root):

    python3 site/publish.py                # render all books and build the website
    python3 site/publish.py --skip-render  # reuse the last build (no new render)

The sources are never modified: the books and _common/ are copied to a build directory outside
the repository (system temporary folder, or LAB0_BUILD if set), Quarto renders there, and only
_publish/ is written inside the repository.

Output:

    _publish/
    ├── index.html                        # series homepage
    ├── .nojekyll                         # preserve directories such as *_files
    ├── fonts/                            # Liberation Sans and Mono (from _common/fonts)
    ├── <next book>/cover-a.png           # only the cover (NEXT_BOOKS)
    └── <book>/
        ├── cover-a.png                   # thumbnail of the cover
        ├── side-p/chapters/NN-*.html
        └── side-j/                       # side J website (guides + notebook viewer)
            ├── notebooks.html            # list of all notebooks
            ├── <lang>/<id>.html          # notebook with its saved outputs (lang: julia, python)
            ├── <lang>/<id>.ipynb         # the notebook itself (download)
            └── data/                     # shared data files (csv, json, xml, xlsx)

Uses only the Python standard library. Requires Quarto.
Reader-facing text remains in Spanish, the language of the series.
"""
import datetime
import html
import json
import pathlib
import re
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "_publish"
# Copy of the sources where everything is rendered (figures, PDF, slides, side J site)
BUILD = pathlib.Path(os.environ.get("LAB0_BUILD") or pathlib.Path(tempfile.gettempdir()) / "lab0-books-build")
# Generated files that are never copied to the build directory
BUILD_IGNORE = shutil.ignore_patterns("_output", "_site", ".quarto", "*_files", ".DS_Store",
                                      "*conflicted copy*", "__pycache__", ".ipynb_checkpoints",
                                      ".claude", "*.pdf")
TEMPLATE = ROOT / "site" / "template.html"

# Colab links target the master branch. The repository must be public and the
# notebooks must be available on that branch for those links to work.
GITHUB_REPOSITORY = "rlinfati/lab0-books"
GITHUB_BRANCH = "master"

# Download service of the PDF (sides A and B): <DOWNLOADS>/<book directory>/<a|b>
DOWNLOADS = "https://books.m0.cl"
# False if the service is not running: the website and the release notes say «próximamente».
DOWNLOADS_OPEN = True

def version_label(version=None):
    """Version shown in everything that is published.

    A release (a tag v<version>, or `version` given by site/release.py): the version,
    «0.2026.12.31». GitHub Actions on a branch (master): the date and the commit, «22-12-2026 (a1b2c3d)».
    Anywhere else (a local build): the date, «22-12-2026»."""
    today = datetime.date.today().strftime("%d-%m-%Y")
    if version:
        return version
    tag = os.environ.get("GITHUB_REF_NAME", "")
    if os.environ.get("GITHUB_REF_TYPE") == "tag" and re.fullmatch(r"v\d.*", tag):
        return tag[1:]
    if os.environ.get("GITHUB_ACTIONS") == "true" and os.environ.get("GITHUB_SHA"):
        return f"{today} ({os.environ['GITHUB_SHA'][:7]})"
    return today


def version_phrase(label):
    """«Versión del 22-12-2026» for a date (with or without commit), «Versión 0.2026.12.31» for a release."""
    return f"Versión del {label}" if re.match(r"\d\d-\d\d-\d{4}", label) else f"Versión {label}"


def stamp_version(book, label):
    """Write the version to the build copy, never to the sources.

    PDF: _typst/common/version.typ (copytree copied the symbolic link as files, so the book has
    its own copy). Side J: the page date (`date: today`) cannot hold a commit or a version
    number, so it is replaced by the version at the end of the page footer."""
    is_date = "true" if re.match(r"\d\d-\d\d-\d{4}", label) else "false"
    (BUILD / book["directory"] / "_typst" / "common" / "version.typ").write_text(
        "// Escrito por site/publish.py en la copia de compilación (no en las fuentes).\n"
        f"#let version = {json.dumps(label, ensure_ascii=False)}\n"
        f"#let es-fecha = {is_date}\n"
        f"#let frase-version = {json.dumps(version_phrase(label), ensure_ascii=False)}\n",
        encoding="utf-8",
    )
    side_j = BUILD / book["directory"] / "side-j" / "_quarto.yml"
    if side_j.exists():
        text = side_j.read_text(encoding="utf-8")
        text = re.sub(r"\n *date: today\n *date-format: \"DD-MM-YYYY\"", "", text)
        text = re.sub(r'(page-footer:\n *center: "[^"]*)"', lambda m: f'{m.group(1)} · {version_phrase(label)}"', text)
        side_j.write_text(text, encoding="utf-8")


# Liberation fonts for the website and the side J pages (side-j/fonts.css), copied to _publish/fonts/.
FONTS = ROOT / "_common" / "fonts"

# Books in website display order.
BOOKS = [
    {
        "directory": "linear-modeling",
        "filename": "from-problem-to-model",
        "title": "Del problema al modelo",
        "subtitle": "Cómo plantear modelos de optimización lineal",
        "description": (
            "Cómo mirar un problema de producción, logística, energía o servicios y "
            "convertirlo en un modelo de optimización lineal: variables con su unidad, "
            "restricciones de capacidad, demanda, balance, mezcla y varios períodos, índices, "
            "método gráfico y lectura de la solución. Todos los ejemplos ocurren en Empresas "
            "Collao, un holding ficticio."
        ),
    },
    {
        "directory": "simplex-sensitivity",
        "filename": "from-model-to-solution",
        "title": "Del modelo a la solución",
        "subtitle": "Cómo resolver e interpretar modelos de optimización lineal",
        "description": (
            "Qué hace el solver por dentro y cómo leer lo que informa: del gráfico al álgebra, "
            "simplex primal y dual, fase 1 y fase 2, forma matricial, dualidad y análisis de "
            "sensibilidad (precios sombra y rangos). Todo con un mismo caso de Empresas Collao: "
            "los escritorios y estantes de Collao Maderas."
        ),
    },
]


# Books in preparation, in website display order: the website shows only their cover and this text.
# In git, .gitignore lets through only _typst/ and cover/ of each one; nothing else is read here.
NEXT_BOOKS = [
    {
        "directory": "networks",
        "title": "De los nodos a la solución",
        "subtitle": "Modelos y algoritmos de optimización en redes",
        "description": (
            "Problemas que se dibujan como un grafo, con nodos y arcos: transporte, asignación, "
            "caminos mínimos, árboles de expansión, flujo máximo, flujo de costo mínimo y redes "
            "en el tiempo."
        ),
    },
    {
        "directory": "integer-programming",
        "title": "De las decisiones al modelo entero",
        "subtitle": "Modelación entera y problemas clásicos de optimización combinatoria",
        "description": (
            "Decisiones que no se pueden fraccionar: relaciones lógicas, costos fijos, mochila, "
            "cubrimiento, localización, vendedor viajero, ruteo de vehículos y secuenciación."
        ),
    },
    {
        "directory": "branch-cut-and-price",
        "title": "Del modelo entero a la solución",
        "subtitle": "Ramificación, cortes, generación de columnas y filas para problemas combinatorios",
        "description": (
            "Cómo se resuelve un modelo con variables enteras: relajaciones y cotas, ramificación y "
            "acotamiento, planos de corte, generación de columnas y cómo se combinan."
        ),
    },
    {
        "directory": "metaheuristics",
        "title": "De una solución a una mejor",
        "subtitle": "Complejidad, heurísticas y metaheurísticas para problemas combinatorios",
        "description": (
            "Cómo encontrar buenas soluciones y saber cuán buenas son: heurísticas "
            "constructivas, heurísticas de mejora, y metaheurísticas de trayectoria y poblacionales."
        ),
    },
]


def colab_url(book_directory, language, notebook_name):
    """Open a side J notebook from GitHub in Google Colab (same pattern as _common/colab.lua)."""
    return (f"https://colab.research.google.com/github/{GITHUB_REPOSITORY}/blob/{GITHUB_BRANCH}/"
            f"{book_directory}/side-j/{language}/{notebook_name}")


def book_order(book_directory):
    """Return a sort key that puts notebook IDs in the order of the book.

    Order: chapter, side A (ej) before side B (eb), and position of the line «Código en el lado J: `id`»."""
    texts = {}

    def key(identifier):
        if not re.match(r"e[jb]-\d\d-", identifier):  # appendices and the template go last
            return ("99", True, 0, identifier)
        kind, chapter = identifier[:2], identifier[3:5]
        if (kind, chapter) not in texts:
            files = sorted((book_directory / "chapters").glob(f"{chapter}-*-{kind[1].replace('j', 'a')}.qmd"))
            texts[kind, chapter] = "".join(file.read_text(encoding="utf-8") for file in files)
        text = texts[kind, chapter]
        match = (re.search(rf"Código en el lado J: .*`{identifier}`", text)
                 or re.search(rf"`{identifier}`", text))
        position = match.end() if match else len(text)
        return (chapter, kind != "ej", position, identifier)

    return key


def order_notebook_list(book):
    """List the notebooks of side-j/notebooks.qmd in the order of the book (in BUILD only)."""
    side_j = BUILD / book["directory"] / "side-j"
    page = side_j / "notebooks.qmd"
    text = page.read_text(encoding="utf-8")
    for language in ("julia", "python"):
        names = sorted((file.stem for file in (side_j / language).glob("*.ipynb") if file.stem != "template"),
                       key=book_order(BUILD / book["directory"]))
        pattern = f'      - "{language}/*.ipynb"\n      - "!{language}/template.ipynb"'
        if pattern not in text:
            raise SystemExit(f"Notebook list not found in {page}")
        text = text.replace(pattern, "\n".join(f'      - "{language}/{name}.ipynb"' for name in names))
    page.write_text(text, encoding="utf-8")


def back_cover(book):
    """Back-cover text (`#let resumen = [...]` in `<book>/_typst/book.typ`) as one paragraph.

    It goes to the release notes and to the Zenodo record (site/zenodo.py)."""
    source = (ROOT / book["directory"] / "_typst" / "book.typ").read_text(encoding="utf-8")
    match = re.search(r"^#let resumen = \[\n(.*?)\n\]", source, re.S | re.M)
    if not match:
        raise SystemExit(f"No `#let resumen = [...]` in {book['directory']}/_typst/book.typ")
    return " ".join(match.group(1).split())


def copy_sources(books=None):
    """Copy each book and _common/ to BUILD (books use ../_common for fonts and shared files).

    Symbolic links (_typst/common, _revealjs) are copied as the files they point to."""
    if BUILD.exists():
        shutil.rmtree(BUILD)
    for name in ["_common"] + [book["directory"] for book in (books or BOOKS)]:
        shutil.copytree(ROOT / name, BUILD / name, ignore=BUILD_IGNORE)
    print("» sources copied to", BUILD)


def render_book(book, pdf=True, slides=True, side_j=True, label=None):
    """Render figures, sides A and B (pdf), side P (slides) and the side J website, in BUILD.

    The version (`label`, from version_label) goes to the PDF and the side J website via
    stamp_version, and to the slides as metadata (`frase-version`)."""
    directory = BUILD / book["directory"]
    label = label or version_label()
    stamp_version(book, label)
    # Figures (Typst + CeTZ) are compiled to SVG first: the SVG files are outputs, not sources.
    print("»", book["directory"], "sh ../_common/compile-figures.sh")
    subprocess.run(["sh", str(BUILD / "_common" / "compile-figures.sh")], cwd=directory, check=True)
    for profile in ((None, "b") if pdf else ()) + (("p",) if slides else ()):
        command = ["quarto", "render"] + (["--profile", profile] if profile else [])
        if profile == "p":
            command += ["--to", "revealjs"]  # the Typst format in _quarto.yml is for A and B only
            command += ["-M", f"frase-version:{version_phrase(label)}"]
        print("»", book["directory"], " ".join(command))
        subprocess.run(command, cwd=directory, check=True)
    if not side_j:
        return
    order_notebook_list(book)
    print("»", book["directory"], "side-j: quarto render")
    subprocess.run(["quarto", "render"], cwd=directory / "side-j", check=True)


def create_thumbnail(png, book_directory):
    """Draw the series cover (_typst/common/cover.typ) without the side label, as a PNG, using the
    Typst bundled with Quarto."""
    document = book_directory / "_thumbnail.typ"
    document.write_text(
        '#import "_typst/common/cover.typ": portada\n'
        '#set page(paper: "us-letter", margin: 0pt)\n'
        '#portada(lado: none)\n',
        encoding="utf-8",
    )
    subprocess.run(
        ["quarto", "typst", "compile", "--root", str(book_directory),
         "--font-path", str(FONTS), "--ppi", "110", str(document), str(png)],
        check=True,
    )
    document.unlink()


def slide_decks(slides_directory):
    """Return (number, chapter title, HTML path) for published slides."""
    result = []
    for html_file in sorted((slides_directory / "chapters").glob("*.html")):
        text = html_file.read_text(encoding="utf-8")
        title_match = re.search(r'<p class="portada-capitulo">(.*?)</p>', text, re.S)
        chapter = re.sub(r"<[^>]+>", "", title_match.group(1)).strip() if title_match else html_file.stem
        number_match = re.match(r"(\d+)", html_file.stem)
        number = str(int(number_match.group(1))) if number_match else ""
        result.append((number, chapter, html_file))
    return result


def notebooks(code_directory):
    """Return (ID, title, [(language, path)]) for side J notebooks."""
    entries = {}
    for language in ("julia", "python"):
        for notebook in sorted((code_directory / language).glob("*.ipynb")):
            title = notebook.stem
            try:
                cells = json.loads(notebook.read_text(encoding="utf-8"))["cells"]
                first_line = "".join(cells[0]["source"]).splitlines()[0]
                title = first_line.lstrip("# ").split("·", 1)[-1].strip()
            except (KeyError, IndexError, ValueError):
                pass
            entries.setdefault(notebook.stem, [title, []])[1].append((language, notebook))
    order = book_order(code_directory.parent)
    return [(identifier, entry[0], entry[1])
            for identifier, entry in sorted(entries.items(), key=lambda item: order(item[0]))]


def build_book(book):
    source = BUILD / book["directory"] / "_output"
    destination = OUTPUT / book["directory"]
    destination.mkdir(parents=True)
    relative_path = book["directory"]

    create_thumbnail(destination / "cover-a.png", BUILD / book["directory"])
    if (source / "side-p").exists():
        shutil.copytree(source / "side-p", destination / "side-p")
    guides_site = BUILD / book["directory"] / "side-j" / "_site"
    if guides_site.exists():
        shutil.copytree(guides_site, destination / "side-j", dirs_exist_ok=True)

    escape = html.escape
    # Fila 1: lados A y B. Fila 2: lado J. Fila 3: lado P (las dos últimas, tarjetas anchas).
    cards = []
    for side, name in (("a", "TEORÍA"), ("b", "EJERCICIOS")):
        download = (f'<a class="boton" href="{DOWNLOADS}/{relative_path}/{side}">Descargar PDF</a>'
                    '<p class="nota">Gratis, con verificación de correo.</p>' if DOWNLOADS_OPEN else
                    '<p class="nota">PDF: próximamente.</p>')
        cards.append(f'<div class="caja"><h3>LADO {side.upper()} · {name}</h3>{download}</div>')
    code_directory = ROOT / book["directory"] / "side-j"
    data_directory = code_directory / "data"
    if data_directory.exists():
        shutil.copytree(data_directory, destination / "side-j" / "data", dirs_exist_ok=True)
    notebook_entries = notebooks(code_directory)
    if notebook_entries:
        items = []
        for identifier, title, files in notebook_entries:
            links = []
            for language, notebook in files:
                notebook_destination = destination / "side-j" / language / notebook.name
                notebook_destination.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(notebook, notebook_destination)
                language_name = "Julia" if language == "julia" else "Python"
                base = f"{relative_path}/side-j/{language}/{notebook.stem}"
                viewer = (f'<a href="{base}.html">ver</a> · '
                          if notebook_destination.with_suffix(".html").exists() else "")
                links.append(f'{language_name}: {viewer}<a href="{colab_url(relative_path, language, notebook.name)}">Colab</a>'
                             f' · <a href="{base}.ipynb" download>descargar</a>')
            items.append(f"<li><b>{escape(identifier)}</b> {escape(title)}<br><small>{' — '.join(links)}</small></li>")
        buttons = ""
        if (destination / "side-j" / "notebooks.html").exists():
            buttons += f'<a class="boton" href="{relative_path}/side-j/notebooks.html">Notebooks</a>'
        if (destination / "side-j" / "index.html").exists():
            buttons += f'<a class="boton" href="{relative_path}/side-j/index.html">Guías</a>'
        cards.append('<div class="caja caja-ancha"><h3>LADO J · NOTEBOOKS</h3>' +
                     (f"<p>{buttons}</p>" if buttons else "") +
                     f'<details><summary>{len(notebook_entries)} notebooks (Julia y Python)</summary><ul>'
                     + "".join(items) + "</ul></details></div>")
    else:
        cards.append('<div class="caja caja-ancha"><h3>LADO J · NOTEBOOKS</h3>'
                     '<p class="nota">Notebooks en Julia y Python: en preparación.</p></div>')
    decks = slide_decks(destination / "side-p") if (destination / "side-p").exists() else []
    if decks:
        items = []
        for number, chapter, html_file in decks:
            links = f'<a href="{relative_path}/side-p/chapters/{html_file.name}">slides</a>'
            items.append(f"<li>{escape(number)}. {escape(chapter)} — {links}</li>")
        cards.append('<div class="caja caja-ancha"><h3>LADO P · PRESENTACIONES</h3><ul class="decks">'
                     + "".join(items) + "</ul></div>")
    else:
        cards.append('<div class="caja caja-ancha"><h3>LADO P · PRESENTACIONES</h3>'
                     '<p class="nota">En preparación.</p></div>')

    cover = (f'<img class="portada" src="{relative_path}/cover-a.png" '
             f'alt="Portada de {escape(book["title"])}">')
    return f"""    <article class="libro" id="{relative_path}">
      <div>{cover}</div>
      <div>
        <h2>{escape(book["title"])}</h2>
        <p class="sub">{escape(book["subtitle"])}</p>
        <p>{escape(book["description"])}</p>
        <div class="descargas">
          {"".join(cards)}
        </div>
      </div>
    </article>"""


def build_next_book(book):
    """Card of a book in preparation. Only its cover is built: _typst/ and cover/ are the only
    folders copied to BUILD, so its chapters cannot reach the website."""
    name = book["directory"]
    build = BUILD / name
    if build.exists():
        shutil.rmtree(build)
    for folder in ("_typst", "cover"):
        shutil.copytree(ROOT / name / folder, build / folder, ignore=BUILD_IGNORE)
    (BUILD / "_common").mkdir(parents=True, exist_ok=True)
    shutil.copytree(ROOT / "_common" / "cover", BUILD / "_common" / "cover",
                    ignore=BUILD_IGNORE, dirs_exist_ok=True)
    subprocess.run([sys.executable, "cover/generate-drawing.py"], cwd=build, check=True)
    (OUTPUT / name).mkdir()
    create_thumbnail(OUTPUT / name / "cover-a.png", build)
    escape = html.escape
    return f"""      <article class="proximo" id="{name}">
        <img class="portada" src="{name}/cover-a.png" alt="Portada de {escape(book["title"])}">
        <div>
          <p class="estado">EN PREPARACIÓN</p>
          <h3>{escape(book["title"])}</h3>
          <p class="sub">{escape(book["subtitle"])}</p>
          <p>{escape(book["description"])}</p>
        </div>
      </article>"""


def validate_output():
    """Stop publication if the build is incomplete."""
    required_files = [OUTPUT / "index.html"]
    for book in BOOKS:
        directory = OUTPUT / book["directory"]
        required_files.extend([directory / "cover-a.png", directory / "side-j/index.html",
                               directory / "side-j/notebooks.html"])
        for notebook in (ROOT / book["directory"] / "side-j").glob("*/*.ipynb"):
            language = notebook.parent.name
            required_files.append(directory / "side-j" / language / notebook.with_suffix(".html").name)
        decks = list((directory / "side-p/chapters").glob("*.html"))
        if not decks:
            raise SystemExit(f"Missing slides for {book['directory']}")
    for book in NEXT_BOOKS:
        directory = OUTPUT / book["directory"]
        required_files.append(directory / "cover-a.png")
        if [file.name for file in directory.iterdir()] != ["cover-a.png"]:
            raise SystemExit(f"Only the cover of {book['directory']} may be published")
    if any(OUTPUT.rglob("*.pdf")):
        raise SystemExit("The website must not contain PDF: the download service delivers them")
    for file in required_files:
        if not file.is_file() or file.stat().st_size == 0:
            raise SystemExit(f"Missing or empty file: {file}")


def main():
    if "--skip-render" not in sys.argv:
        copy_sources()
        for book in BOOKS:
            render_book(book, pdf=False, label=version_label())
    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    OUTPUT.mkdir()
    (OUTPUT / ".nojekyll").write_text("", encoding="utf-8")
    (OUTPUT / "fonts").mkdir()
    for font in sorted(FONTS.glob("Liberation*.ttf")) + sorted(FONTS.glob("LICENSE-Liberation*")):
        shutil.copy2(font, OUTPUT / "fonts" / font.name)
    cards = "\n".join(build_book(book) for book in BOOKS)
    next_cards = "\n".join(build_next_book(book) for book in NEXT_BOOKS)
    page = TEMPLATE.read_text(encoding="utf-8")
    page = page.replace("{{BOOKS}}", cards).replace("{{NEXT_BOOKS}}", next_cards).replace("{{VERSION}}", version_phrase(version_label()))
    (OUTPUT / "index.html").write_text(page, encoding="utf-8")
    if "--skip-render" not in sys.argv:
        validate_output()
    print(f"Site ready at {OUTPUT}")


if __name__ == "__main__":
    main()
