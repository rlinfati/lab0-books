"""Build the PDF of the whole series in `_release/v<version>/`, for the download service.

Usage (from the repository root):

    python3 site/release.py v<version>    # e.g. v0.2026.12.31 (the git tag)
    python3 site/release.py               # same files, in _release/dev/
    python3 site/release.py draft <folder> <a|b|j|p>   # one side of one book, only local

A draft works with any book folder, also one that is not in publish.BOOKS. It goes to
_release/draft/<folder>/ (the PDF for a and b; the directories side-p/ and side-j/ for p and j), has
no footer reserved, does not require pypdf and is never published.

Output (earlier versions in _release/ are kept):

    _release/v<version>/
    ├── <filename>-side-a.pdf     # side A of each book: the book
    ├── <filename>-side-b.pdf     # side B of each book: the exercises
    ├── current.json              # what the download service (_books_m0_cl/) delivers
    ├── title.txt                 # release title
    └── notes.md                  # release notes: back-cover texts

Only sides A and B of every book in publish.BOOKS; sides P and J are on the website. Every page of
the PDF except the covers has an empty footer of fixed length, where the download service writes
the reader's e-mail address (see reserve_footer). The workflow quarto-release.yml uploads the PDF
and current.json to the private R2 bucket; the GitHub release has only the notes, without files.
In GitHub Actions, the directory is also written to $GITHUB_OUTPUT as `dir`.

Like site/publish.py, it renders in a copy of the sources outside the repository (BUILD) and
never modifies the sources. Requires Quarto and, except for drafts, pypdf
(python3 -m pip install pypdf).
"""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys

import publish

try:
    from pypdf import PdfReader, PdfWriter
    from pypdf.generic import (ArrayObject, DictionaryObject, FloatObject, NameObject as Name,
                               StreamObject)
except ImportError:
    PdfReader = None  # drafts do not need it; main() stops if it is missing

RELEASE = publish.ROOT / "_release"
SERIES = "Colección de Libros de Investigación Operativa"

# Bytes reserved for the footer (_books_m0_cl/src/mark.js fills them)
FOOTER_LENGTH = 1024
FOOTER_SENTINEL = b"%LAB0-MARK"


def reserve_footer(source, target):
    """Copy the PDF adding a shared, empty footer to all pages except the covers (first and last).

    The footer is a single form XObject whose content stream is uncompressed and has a fixed length:
    the download service overwrites only those bytes. Returns their position and the file size."""
    writer = PdfWriter(clone_from=PdfReader(source))
    writer.pdf_header = "%PDF-1.7"

    def add_stream(data, **entries):
        stream = StreamObject()
        stream.set_data(data)
        stream.update({Name(f"/{key}"): value for key, value in entries.items()})
        return writer._add_object(stream)

    font = writer._add_object(DictionaryObject({
        Name("/Type"): Name("/Font"), Name("/Subtype"): Name("/Type1"),
        Name("/BaseFont"): Name("/Helvetica"), Name("/Encoding"): Name("/WinAnsiEncoding")}))
    footer = add_stream(
        FOOTER_SENTINEL.ljust(FOOTER_LENGTH - 1) + b"\n",
        Type=Name("/XObject"), Subtype=Name("/Form"),
        BBox=ArrayObject(FloatObject(value) for value in (0, 0, 612, 40)),
        Resources=DictionaryObject({Name("/Font"): DictionaryObject({Name("/F"): font})}))
    before = add_stream(b"q\n")
    # An artifact: screen readers skip it, like any page footer
    after = add_stream(b"\nQ\n/Artifact <</Type/Pagination/Subtype/Footer>> BDC\nq /Lab0Mark Do Q\nEMC\n")
    for page in writer.pages[1:-1]:
        objects = page["/Resources"].setdefault(Name("/XObject"), DictionaryObject()).get_object()
        objects[Name("/Lab0Mark")] = footer
        page[Name("/Contents")] = ArrayObject([before, page.raw_get("/Contents"), after])
    writer.write(target)

    data = target.read_bytes()
    offset = data.find(FOOTER_SENTINEL)
    if data.count(FOOTER_SENTINEL) != 1 or not data[offset + FOOTER_LENGTH:].lstrip().startswith(b"endstream"):
        raise SystemExit(f"The footer could not be reserved in {target.name}")
    return {"offset": offset, "length": FOOTER_LENGTH, "size": len(data)}


def draft(folder, side):
    """Render one side of one book in its own build directory and copy it to _release/draft/<folder>/."""
    folder = folder.rstrip("/")
    source = publish.ROOT / folder
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", folder) or not (source / "_quarto.yml").is_file():
        raise SystemExit(f"Not a book folder: {folder}")
    config = source / ("side-j/_quarto.yml" if side == "j" else f"_quarto-{side}.yml")
    if not config.is_file():
        raise SystemExit(f"{folder} has no side {side.upper()} yet (missing {config.relative_to(publish.ROOT)})")

    # Not the directory of publish.py: its --skip-render reuses the last build
    publish.BUILD = publish.BUILD.with_name(publish.BUILD.name + "-draft")
    book = {"directory": folder}
    publish.copy_sources([book])
    label = publish.version_label()
    publish.stamp_version(book, label)
    directory = publish.BUILD / folder
    subprocess.run(["sh", str(publish.BUILD / "_common" / "compile-figures.sh")], cwd=directory, check=True)
    command = ["quarto", "render"]
    if side == "j":
        publish.order_notebook_list(book)
        directory = directory / "side-j"
    else:
        command += ["--profile", side]
    if side == "p":
        command += ["--to", "revealjs", "-M", f"frase-version:{publish.version_phrase(label)}"]
    subprocess.run(command, cwd=directory, check=True)

    target = RELEASE / "draft" / folder
    target.mkdir(parents=True, exist_ok=True)
    if side in "ab":
        pdfs = sorted((directory / "_output" / f"side-{side}").glob("*.pdf"))
        if len(pdfs) != 1:
            raise SystemExit(f"Expected one PDF of side {side.upper()}, found {len(pdfs)}")
        result = target / pdfs[0].name
        shutil.copy2(pdfs[0], result)
    else:
        output = directory / ("_site" if side == "j" else "_output/side-p")
        result = target / f"side-{side}"
        if result.exists():
            shutil.rmtree(result)
        shutil.copytree(output, result)
    print(f"» {result.relative_to(publish.ROOT)}")


def main():
    if sys.argv[1:2] == ["draft"]:
        if len(sys.argv) != 4 or sys.argv[3] not in ("a", "b", "j", "p"):
            raise SystemExit(__doc__)
        return draft(sys.argv[2], sys.argv[3])
    if len(sys.argv) > 2 or (len(sys.argv) == 2 and not re.fullmatch(r"v\d[\w.-]*", sys.argv[1])):
        raise SystemExit(__doc__)
    if PdfReader is None:
        raise SystemExit("Missing pypdf: python3 -m pip install pypdf")
    version = sys.argv[1][1:] if len(sys.argv) == 2 else None
    release = RELEASE / (f"v{version}" if version else "dev")

    publish.copy_sources()
    # Version printed in the PDF: «0.2026.12.31» (also when the workflow is run by hand with a tag)
    label = publish.version_label(version)
    notes = []
    books = {}
    if release.exists():
        shutil.rmtree(release)
    release.mkdir(parents=True)
    for book in publish.BOOKS:
        publish.render_book(book, slides=False, side_j=False, label=label)
        name = book["filename"]
        output = publish.BUILD / book["directory"] / "_output"
        sides = {}
        for side in ("a", "b"):
            pdf = output / f"side-{side}" / f"{name}-side-{side}.pdf"
            if not pdf.is_file():
                raise SystemExit(f"Missing {pdf}")
            footer = reserve_footer(pdf, release / pdf.name)
            # The key depends on the content: a repeated release never mixes old and new files
            digest = hashlib.sha256((release / pdf.name).read_bytes()).hexdigest()[:12]
            sides[side] = {"key": f"{release.name}/{digest}/{pdf.name}", "name": pdf.name, **footer}
        books[book["directory"]] = {"title": book["title"], "sides": sides}
        notes.append(
            f"**{book['title']}**: {book['subtitle']}.\n\n{publish.back_cover(book)}\n\n"
            + (f"- [Lado A · Teoría (PDF)]({publish.DOWNLOADS}/{book['directory']}/a)\n"
               f"- [Lado B · Ejercicios (PDF)]({publish.DOWNLOADS}/{book['directory']}/b)\n"
               if publish.DOWNLOADS_OPEN else "")
        )

    (release / "current.json").write_text(
        json.dumps({"version": label, "books": books}, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    (release / "title.txt").write_text(f"{SERIES} — versión {version or 'dev'}", encoding="utf-8")
    (release / "notes.md").write_text(
        f"{SERIES}, en español.\n\n"
        + "\n".join(notes)
        + ("\nLa descarga de los PDF es gratuita, con verificación de correo."
           if publish.DOWNLOADS_OPEN else "\nDescarga de los PDF: próximamente.")
        + " Los notebooks (lado J) y las presentaciones (lado P) están en el "
        "sitio: https://rlinfati.github.io/lab0-books\n\n"
        "Rodrigo Linfati · Licencia CC BY-NC-SA 4.0\n",
        encoding="utf-8",
    )
    for file in sorted(release.iterdir()):
        print(f"» {file.relative_to(publish.ROOT)}  ({file.stat().st_size // 1024} KiB)")
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output_file:
            output_file.write(f"dir={release.relative_to(publish.ROOT)}\n")


if __name__ == "__main__":
    main()
