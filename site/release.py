"""Build the release files of the whole series in `_release/v<version>/`, for a GitHub release.

Usage (from the repository root):

    python3 site/release.py v<version>    # e.g. v0.2026.12.31 (the git tag)
    python3 site/release.py               # same files, in _release/dev/

Output (earlier versions in _release/ are kept):

    _release/v<version>/
    ├── <filename>-side-a.pdf     # side A of each book: the book
    ├── <filename>-side-b.pdf     # side B of each book: the exercises
    ├── title.txt                 # release title
    └── notes.md                  # release notes: back-cover texts

The release has only sides A and B of every book in publish.BOOKS; sides P and J are on the
website. In GitHub Actions, the directory is also written to $GITHUB_OUTPUT as `dir`.

Like site/publish.py, it renders in a copy of the sources outside the repository (BUILD) and
never modifies the sources. Uses only the Python standard library. Requires Quarto.
"""
import os
import re
import shutil
import sys

import publish

RELEASE = publish.ROOT / "_release"
SERIES = "Cuadernos de Investigación Operativa"


def back_cover(book):
    """Back-cover text (`#let resumen = [...]` in `<book>/_typst/book.typ`) as one paragraph.

    It goes to the release notes. (Each book is uploaded to Zenodo by hand, as its own record,
    with this text as its description.)"""
    source = (publish.ROOT / book["directory"] / "_typst" / "book.typ").read_text(encoding="utf-8")
    match = re.search(r"^#let resumen = \[\n(.*?)\n\]", source, re.S | re.M)
    if not match:
        raise SystemExit(f"No `#let resumen = [...]` in {book['directory']}/_typst/book.typ")
    return " ".join(match.group(1).split())


def main():
    if len(sys.argv) > 2 or (len(sys.argv) == 2 and not re.fullmatch(r"v\d[\w.-]*", sys.argv[1])):
        raise SystemExit(__doc__)
    version = sys.argv[1][1:] if len(sys.argv) == 2 else None
    release = RELEASE / (f"v{version}" if version else "dev")

    publish.copy_sources()
    # Version printed in the PDF: «0.2026.12.31» (also when the workflow is run by hand with a tag)
    label = publish.version_label(version)
    notes = []
    if release.exists():
        shutil.rmtree(release)
    release.mkdir(parents=True)
    for book in publish.BOOKS:
        publish.render_book(book, slides=False, side_j=False, label=label)
        name = book["filename"]
        output = publish.BUILD / book["directory"] / "_output"
        for side in ("a", "b"):
            pdf = output / f"side-{side}" / f"{name}-side-{side}.pdf"
            if not pdf.is_file():
                raise SystemExit(f"Missing {pdf}")
            shutil.copy2(pdf, release / pdf.name)
        notes.append(
            f"**{book['title']}**: {book['subtitle']}.\n\n{back_cover(book)}\n\n"
            f"- `{name}-side-a.pdf`: lado A, la teoría.\n"
            f"- `{name}-side-b.pdf`: lado B, los ejercicios.\n"
        )

    (release / "title.txt").write_text(f"{SERIES} — versión {version or 'dev'}", encoding="utf-8")
    (release / "notes.md").write_text(
        f"Serie «{SERIES}»: libros abiertos de investigación operativa en español.\n\n"
        + "\n".join(notes)
        + "\nLas presentaciones (lado P) y los notebooks en Julia y Python (lado J) están en el "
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
