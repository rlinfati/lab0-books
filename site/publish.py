"""Build the series website in `_publish/`, ready for GitHub Pages.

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
    └── <book>/
        ├── cover-a.png                   # thumbnail of the side A cover
        ├── <book>-side-a.pdf
        ├── <book>-side-b.pdf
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


def colab_url(book_directory, language, notebook_name):
    """Open a side J notebook from GitHub in Google Colab (same pattern as _common/colab.lua)."""
    return (f"https://colab.research.google.com/github/{GITHUB_REPOSITORY}/blob/{GITHUB_BRANCH}/"
            f"{book_directory}/side-j/{language}/{notebook_name}")


def copy_sources(books=None):
    """Copy each book and _common/ to BUILD (books use ../_common for fonts and shared files).

    Symbolic links (_typst/common, _revealjs) are copied as the files they point to."""
    if BUILD.exists():
        shutil.rmtree(BUILD)
    for name in ["_common"] + [book["directory"] for book in (books or BOOKS)]:
        shutil.copytree(ROOT / name, BUILD / name, ignore=BUILD_IGNORE)
    print("» sources copied to", BUILD)


def render_book(book, slides=True, side_j=True, label=None):
    """Render figures and sides A and B, plus side P (slides) and the side J website, in BUILD.

    The version (`label`, from version_label) goes to the PDF and the side J website via
    stamp_version, and to the slides as metadata (`frase-version`)."""
    directory = BUILD / book["directory"]
    label = label or version_label()
    stamp_version(book, label)
    # Figures (Typst + CeTZ) are compiled to SVG first: the SVG files are outputs, not sources.
    print("»", book["directory"], "sh ../_common/compile-figures.sh")
    subprocess.run(["sh", str(BUILD / "_common" / "compile-figures.sh")], cwd=directory, check=True)
    for profile in (None, "b", "p") if slides else (None, "b"):
        command = ["quarto", "render"] + (["--profile", profile] if profile else [])
        if profile == "p":
            command += ["--to", "revealjs"]  # the Typst format in _quarto.yml is for A and B only
            command += ["-M", f"frase-version:{version_phrase(label)}"]
        print("»", book["directory"], " ".join(command))
        subprocess.run(command, cwd=directory, check=True)
    if not side_j:
        return
    print("»", book["directory"], "side-j: quarto render")
    subprocess.run(["quarto", "render"], cwd=directory / "side-j", check=True)


def create_thumbnail(pdf, png, book_directory):
    """Export the cover as a PNG using the Typst bundled with Quarto.

    If the book has _typst/common/cover.typ (the series cover), the cover is drawn without the side label
    (portada(lado: none)); otherwise the first page of the side A PDF is used."""
    cover = book_directory / "_typst" / "common" / "cover.typ"
    if cover.exists():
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
        return
    document = png.with_suffix(".typ")
    document.write_text(
        '#set page(width: 440pt, height: auto, margin: 0pt)\n'
        f'#image("{pdf.name}", page: 1, width: 100%)\n',
        encoding="utf-8",
    )
    subprocess.run(
        ["quarto", "typst", "compile", "--root", str(pdf.parent), "--ppi", "110",
         str(document), str(png)],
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
    return [(identifier, entry[0], entry[1]) for identifier, entry in sorted(entries.items())]


def build_book(book):
    source = BUILD / book["directory"] / "_output"
    destination = OUTPUT / book["directory"]
    destination.mkdir(parents=True)
    relative_path = book["directory"]

    pdf_a = source / "side-a" / f"{book['filename']}-side-a.pdf"
    pdf_b = source / "side-b" / f"{book['filename']}-side-b.pdf"
    for pdf in (pdf_a, pdf_b):
        if pdf.exists():
            shutil.copy2(pdf, destination / pdf.name)
    if pdf_a.exists():
        create_thumbnail(destination / pdf_a.name, destination / "cover-a.png", BUILD / book["directory"])
    if (source / "side-p").exists():
        shutil.copytree(source / "side-p", destination / "side-p")
    guides_site = BUILD / book["directory"] / "side-j" / "_site"
    if guides_site.exists():
        shutil.copytree(guides_site, destination / "side-j", dirs_exist_ok=True)

    escape = html.escape
    # Fila 1: lados A y B. Fila 2: lado J. Fila 3: lado P (las dos últimas, tarjetas anchas).
    cards = []
    if pdf_a.exists():
        cards.append(
            '<div class="caja"><h3>LADO A · TEORÍA</h3>'
            f'<a class="boton" href="{relative_path}/{pdf_a.name}">Descargar PDF</a></div>'
        )
    if pdf_b.exists():
        cards.append(
            '<div class="caja"><h3>LADO B · EJERCICIOS</h3>'
            f'<a class="boton" href="{relative_path}/{pdf_b.name}">Descargar PDF</a></div>'
        )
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
        cards.append('<div class="caja caja-ancha"><h3>LADO J · JUPYTER NOTEBOOKS EN JULIA Y PYTHON</h3>' +
                     (f"<p>{buttons}</p>" if buttons else "") +
                     f'<details><summary>{len(notebook_entries)} notebooks (Julia y Python)</summary><ul>'
                     + "".join(items) + "</ul></details></div>")
    else:
        cards.append('<div class="caja caja-ancha"><h3>LADO J · JUPYTER NOTEBOOKS EN JULIA Y PYTHON</h3>'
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
             f'alt="Portada de {escape(book["title"])}">') if pdf_a.exists() else ""
    return f"""    <article class="libro">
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


def validate_output():
    """Stop publication if the build is incomplete."""
    required_files = [OUTPUT / "index.html"]
    for book in BOOKS:
        directory = OUTPUT / book["directory"]
        required_files.extend(
            directory / f"{book['filename']}-side-{side}.pdf" for side in ("a", "b")
        )
        required_files.extend([directory / "cover-a.png", directory / "side-j/index.html",
                               directory / "side-j/notebooks.html"])
        for notebook in (ROOT / book["directory"] / "side-j").glob("*/*.ipynb"):
            language = notebook.parent.name
            required_files.append(directory / "side-j" / language / notebook.with_suffix(".html").name)
        decks = list((directory / "side-p/chapters").glob("*.html"))
        if not decks:
            raise SystemExit(f"Missing slides for {book['directory']}")
    for file in required_files:
        if not file.is_file() or file.stat().st_size == 0:
            raise SystemExit(f"Missing or empty file: {file}")


def main():
    if "--skip-render" not in sys.argv:
        copy_sources()
        for book in BOOKS:
            render_book(book, label=version_label())
    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    OUTPUT.mkdir()
    (OUTPUT / ".nojekyll").write_text("", encoding="utf-8")
    (OUTPUT / "fonts").mkdir()
    for font in sorted(FONTS.glob("Liberation*.ttf")) + sorted(FONTS.glob("LICENSE-Liberation*")):
        shutil.copy2(font, OUTPUT / "fonts" / font.name)
    cards = "\n".join(build_book(book) for book in BOOKS)
    page = TEMPLATE.read_text(encoding="utf-8")
    page = page.replace("{{BOOKS}}", cards).replace("{{VERSION}}", version_phrase(version_label()))
    (OUTPUT / "index.html").write_text(page, encoding="utf-8")
    if "--skip-render" not in sys.argv:
        validate_output()
    print(f"Site ready at {OUTPUT}")


if __name__ == "__main__":
    main()
