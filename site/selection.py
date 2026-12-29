"""Create and build editable selections of the books' Reveal.js presentations.

    python3 site/selection.py new /path/to/selection [book ...]
    python3 site/selection.py new /path/to/selection --no-github-action
    python3 site/selection.py github-action /path/to/selection
    python3 site/selection.py list [book ...]
    python3 site/selection.py build /path/to/selection

Python 3.11+, Quarto and the books' usual rendering dependencies are required.
Only the standard library is used. All rendering takes place in a temporary copy.
"""
import argparse
import html
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
try:
    import tomllib
except ModuleNotFoundError:
    raise SystemExit('Se requiere Python 3.11 o posterior (por ejemplo, el entorno conda lab0-books).')

import publish

ROOT = publish.ROOT
BOOKS = {book["directory"]: book for book in publish.BOOKS}


def quoted(value):
    """JSON strings are also TOML basic strings and YAML double-quoted strings."""
    return json.dumps(value, ensure_ascii=False)


def book_names(names):
    names = names or list(BOOKS)
    if len(set(names)) != len(names) or any(name not in BOOKS for name in names):
        raise ValueError(f"Libros válidos (sin repetir): {', '.join(BOOKS)}")
    return names


def chapter_files(book):
    # Match the profile's explicit render list, including its order.
    profile = (ROOT / book / "_quarto-p.yml").read_text(encoding="utf-8")
    paths = re.findall(r"^    - (chapters/[\w-]+-a\.qmd)\s*$", profile, re.M)
    if not paths:
        raise ValueError(f"No se encontraron capítulos en {book}/_quarto-p.yml")
    return [ROOT / book / path for path in paths]


def catalog(book):
    chapters = []
    for source in chapter_files(book):
        title = re.search(r"^# (.+?)(?:\s*\{[^{}]*\})?$", source.read_text(encoding="utf-8"), re.M)
        if not title:
            raise ValueError(f"Falta el título de {source}")
        result = subprocess.run(
            ["quarto", "pandoc", str(source), "--from=markdown", "--to=plain", "--wrap=none",
             "--lua-filter", str(ROOT / "_common/revealjs/chapter.lua"), "-M", "slide-catalog:true"],
            check=True, capture_output=True, text=True,
        )
        data = json.loads(result.stdout)
        data.update(book=book, chapter=source.stem.removesuffix("-a"), title=title.group(1),
                    source=source.relative_to(ROOT / book).as_posix())
        chapters.append(data)
    return chapters


def attribution(book):
    source = (ROOT / book / "_typst/book.typ").read_text(encoding="utf-8")
    doi = re.search(r'^#let doi = "([^"]+)"', source, re.M)
    if not doi:
        raise ValueError(f"Falta el DOI de {book}")
    return (f'Material: *{BOOKS[book]["title"]}*, Rodrigo Linfati, '
            f'[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/), '
            f'[DOI {doi.group(1)}](https://doi.org/{doi.group(1)}). Selección de slides.')


def write_github_action(folder):
    """Add a Pages workflow to a standalone selection repository without overwriting it."""
    if not (folder / 'selection.toml').is_file():
        raise ValueError(f'Falta selection.toml en {folder}')
    destination = folder / '.github/workflows/publish.yml'
    destination.parent.mkdir(parents=True, exist_ok=True)
    with destination.open('x', encoding='utf-8') as output:
        output.write((ROOT / 'site/selection-publish.yml').read_text(encoding='utf-8'))
    print(f'GitHub Action creado en {destination}')


def new_selection(folder, names, introduction=True, github_action=True):
    if folder.exists():
        raise ValueError(f"La carpeta ya existe; no se sobrescribe: {folder}")
    chapters = [chapter for book in book_names(names) for chapter in catalog(book)]
    lines = [
        '# Selección de presentaciones. El orden de [[deck]] es el del índice.',
        '# Quite un bloque [[deck]] completo para excluir un capítulo.',
        '# Descomente identificadores para excluir secciones o slides.',
        'title = "Selección de presentaciones"',
        'subtitle = ""',
        'author = ""',
        f'introduction = {quoted("00-introduction.qmd" if introduction else "")}',
        '',
    ]
    for chapter in chapters:
        lines += ['[[deck]]', f'book = {quoted(chapter["book"])}',
                  f'chapter = {quoted(chapter["chapter"])}  # {chapter["title"]}',
                  'exclude_sections = [']
        for section in chapter["sections"]:
            if not section.get("id"):
                continue
            count = sum(slide["seccion"] == section["id"] for slide in chapter["slides"])
            label = f'{section.get("numero", "")} {section["titulo"]}'.strip()
            lines.append(f'#  {quoted(section["id"])},  # {label} ({count} slides)')
        lines += [']', 'exclude_slides = [']
        for slide in chapter["slides"]:
            lines.append(f'#  {quoted(slide["id"])},  # {slide["titulo"]}')
        lines += [']', '']
    folder.mkdir(parents=True)
    (folder / 'selection.toml').write_text('\n'.join(lines), encoding='utf-8')
    if introduction:
        (folder / '00-introduction.qmd').write_text('''---
title: "Información general"
subtitle: ""
author: ""
---

## Presentación

Escriba aquí el propósito y el público al que se dirige esta selección.

## Organización

Escriba aquí las actividades, los horarios y las indicaciones que correspondan.

## Material

Los capítulos seleccionados aparecen en el índice de presentaciones.
''', encoding='utf-8')
    (folder / '.gitignore').write_text('_site/\n.quarto/\n', encoding='utf-8')
    script = ROOT / 'site/selection.py'
    (folder / 'README.md').write_text(f'''# Selección de presentaciones

Edite `selection.toml`: cambie el título, subtítulo y autor; quite bloques `[[deck]]`
para excluir capítulos, y descomente identificadores en `exclude_sections` o
`exclude_slides` para excluir su contenido. Todos se incluyen por defecto.
El orden de los bloques determina el orden del índice. No se renumeran los capítulos.

`introduction` indica el archivo editable del capítulo 0. Use `introduction = ""`
para omitirlo. Puede agregar imágenes y otros archivos junto a él, con rutas relativas.
Sus campos `title`, `subtitle` y `author` controlan su portada.

Para compilar desde un clon de lab0-books (Python 3.11+, Quarto y las dependencias
habituales de los libros):

```sh
python3 site/selection.py build "{folder}"
```

El script está actualmente en `{script}`. Solo se compila en una copia temporal;
`_site/index.html` es la entrada del sitio resultante. Puede publicar el contenido de
`_site/` en cualquier alojamiento estático. Sirva esa carpeta con un servidor HTTP
para previsualizarla. La compilación usa las fuentes del clon desde el que se ejecuta;
para congelar una versión, use un clon de esa versión del libro.

Los identificadores de sección son los del libro. Los de slides se derivan de sus
títulos; si cambia un título o se inserta otro igual, revise la selección. Un identificador
que deja de existir produce un error, para evitar omisiones silenciosas. Las exclusiones
no reescriben objetivos, resúmenes, enlaces ni referencias al contenido excluido: revíselos.
Los enlaces a PDF y notebooks conservan sus destinos públicos originales.

Cada deck del libro conserva su atribución y licencia. El capítulo 0 es contenido propio.

## Publicación con GitHub Actions

El workflow se crea por defecto. Si lo omitió con `--no-github-action`, puede agregarlo después:

```sh
python3 site/selection.py github-action "{folder}"
```

Guarde el contenido de esta carpeta en la raíz de un repositorio independiente.
En Settings → Pages → Build and deployment → Source seleccione **GitHub Actions**.
El workflow `.github/workflows/publish.yml` compila y publica al subir cambios a `master`;
también permite ejecutarlo manualmente con Run workflow. Si su rama principal se llama
`main`, cambie `branches: [master]` por `branches: [main]` en el workflow.
No sobrescribe un workflow existente ni requiere un token personal para los libros públicos.

El workflow obtiene `rlinfati/lab0-books` desde `master`. Ese repositorio debe contener
`site/selection.py` y sus recursos. Edite `BOOKS_REF` en el workflow para fijar una etiqueta
o commit que los contenga. Solo se publica `_site/`, sin PDF ni las fuentes de la selección.
Los cambios en los libros se recogen en la siguiente ejecución del workflow.

Referencia: [publicar con workflows de GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).
''', encoding='utf-8')
    if github_action:
        write_github_action(folder)
    print(f'Selección creada en {folder} ({len(chapters)} capítulos).')


def read_selection(folder):
    folder = folder.resolve()
    data = tomllib.loads((folder / 'selection.toml').read_text(encoding='utf-8'))
    unknown = set(data) - {'title', 'subtitle', 'author', 'introduction', 'deck'}
    if unknown:
        raise ValueError(f'Campos desconocidos: {sorted(unknown)}')
    for field in ('title', 'subtitle', 'author', 'introduction'):
        if not isinstance(data.get(field, ''), str):
            raise ValueError(f'{field} debe ser texto')
    if not data.get('title', '').strip():
        raise ValueError('Falta title en selection.toml')
    decks = data.get('deck', [])
    if not isinstance(decks, list):
        raise ValueError('Use un bloque [[deck]] por capítulo')
    catalogs, seen = {}, set()
    for deck in decks:
        if not isinstance(deck, dict) or set(deck) - {'book', 'chapter', 'exclude_sections', 'exclude_slides'}:
            raise ValueError('Cada [[deck]] admite book, chapter, exclude_sections y exclude_slides')
        book, chapter = deck.get('book'), deck.get('chapter')
        if not isinstance(book, str) or book not in BOOKS or not isinstance(chapter, str):
            raise ValueError(f'Libro o capítulo no válido: {book!r}, {chapter!r}')
        if (book, chapter) in seen:
            raise ValueError(f'Capítulo repetido: {book}/{chapter}')
        seen.add((book, chapter))
        if book not in catalogs:
            catalogs[book] = {item['chapter']: item for item in catalog(book)}
        if chapter not in catalogs[book]:
            raise ValueError(f'No existe el capítulo {book}/{chapter}')
        item = catalogs[book][chapter]
        for field, valid in (
            ('exclude_sections', {sec.get('id') for sec in item['sections']} - {None}),
            ('exclude_slides', {slide['id'] for slide in item['slides']}),
        ):
            values = deck.get(field, [])
            if not isinstance(values, list) or any(not isinstance(value, str) for value in values):
                raise ValueError(f'{field} debe ser una lista de identificadores: {book}/{chapter}')
            if len(values) != len(set(values)) or set(values) - valid:
                raise ValueError(f'{book}/{chapter}: identificadores repetidos o desconocidos en {field}: {values}')
        remaining = [slide for slide in item['slides']
                     if slide['seccion'] not in deck.get('exclude_sections', [])
                     and slide['id'] not in deck.get('exclude_slides', [])]
        if not remaining:
            raise ValueError(f'El deck {book}/{chapter} queda sin slides')
        deck['catalog'] = item
        deck['remaining'] = len(remaining)
    introduction = data.get('introduction', '')
    if introduction:
        path = (folder / introduction).resolve()
        if not path.is_relative_to(folder) or not path.is_file() or path.suffix != '.qmd':
            raise ValueError('introduction debe ser un .qmd dentro de la carpeta de la selección')
    if not decks and not introduction:
        raise ValueError('La selección debe tener al menos un deck o un capítulo 0')
    return data


def write_index(output, data, entries):
    escape = html.escape
    items = '\n'.join(f'<li><a href="{escape(link, quote=True)}">{escape(title)}</a></li>'
                      for link, title in entries)
    page = f'''<!doctype html>
<html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>{escape(data['title'])}</title>
<style>body{{font:1.1rem/1.6 system-ui;max-width:60rem;margin:3rem auto;padding:0 1.5rem;color:#17324d}}
a{{color:#215c96}}li{{margin:.8rem 0}}h1{{line-height:1.2}}footer{{margin-top:3rem;font-size:.85rem}}</style>
<h1>{escape(data['title'])}</h1><p>{escape(data.get('subtitle', ''))}</p>
<p>{escape(data.get('author', ''))}</p><ul>{items}</ul>
<footer>Los capítulos conservan la numeración de sus libros de origen y su atribución en cada presentación.</footer>
</html>'''
    (output / 'index.html').write_text(page, encoding='utf-8')
    (output / '.nojekyll').touch()


def build_selection(folder):
    data = read_selection(folder)
    # Dedicated, unique build tree: never erase publish.py's shared build or render in Dropbox.
    base = os.environ.get('LAB0_BUILD')
    if base:
        base = Path(base).resolve()
        if base.is_relative_to(ROOT) or 'Dropbox' in base.parts:
            raise ValueError('LAB0_BUILD debe estar fuera del repositorio y de Dropbox')
        base.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='lab0-selection-', dir=base) as temporary:
        build = Path(temporary)
        output = build / 'website'
        output.mkdir()
        books = list(dict.fromkeys(deck['book'] for deck in data.get('deck', [])))
        for name in ['_common'] + books:
            shutil.copytree(ROOT / name, build / name, ignore=publish.BUILD_IGNORE)
        for book in books:
            subprocess.run(['sh', '../_common/compile-figures.sh'], cwd=build / book, check=True)
        entries = []
        if data.get('introduction'):
            render_introduction(folder, data, build, output)
            intro_link = (Path('introduction/chapters') / Path(data['introduction']).with_suffix('.html')).as_posix()
            entries.append((intro_link, '0. Información general'))
        for deck in data.get('deck', []):
            book, chapter = deck['book'], deck['chapter']
            directory = build / book
            selection = directory / '_selection.json'
            selection.write_text(json.dumps({key: deck.get(key, [])
                                            for key in ('exclude_sections', 'exclude_slides')}), encoding='utf-8')
            metadata = directory / '_selection.yml'
            metadata.write_text(
                f'slide-selection: {quoted(str(selection))}\n'
                f'portada-nota: {quoted(attribution(book))}\n'
                f'frase-version: {quoted(publish.version_phrase(publish.version_label()))}\n', encoding='utf-8')
            subprocess.run(['quarto', 'render', deck['catalog']['source'], '--profile', 'p',
                            '--to', 'revealjs', '--metadata-file', str(metadata)], cwd=directory, check=True)
            print(f'» {book}/{chapter}: {deck["remaining"]}/{len(deck["catalog"]["slides"])} slides (más portada).')
            entries.append((f'{book}/chapters/{chapter}-a.html',
                            f'{int(chapter[:2])}. {deck["catalog"]["title"]} · {BOOKS[book]["title"]}'))
        for book in books:
            shutil.copytree(build / book / '_output/side-p', output / book)
        write_index(output, data, entries)
        # Replace only after the whole render succeeds. Other files belong to the user.
        destination = folder / '_site'
        if destination.is_symlink():
            raise ValueError('_site no puede ser un enlace simbólico')
        if destination.exists():
            shutil.rmtree(destination)
        shutil.copytree(output, destination)
    print(f'Sitio listo en {folder / "_site/index.html"}')


def render_introduction(folder, data, build, output):
    directory = build / 'introduction'
    # Copy custom resources, but do not inherit any Quarto project/profile configuration.
    shutil.copytree(folder, directory / 'chapters', ignore=shutil.ignore_patterns(
        '_site', '.git', '.quarto', '*_files', '_quarto*', '__pycache__'))
    source = Path('chapters') / data['introduction']
    shutil.copytree(build / '_common/revealjs', directory / '_revealjs')
    # Keep the editable file at its original depth so all relative resources still resolve.
    fonts_header = directory / '_revealjs/fonts.html'
    fonts_header.write_text(fonts_header.read_text(encoding='utf-8').replace(
        '../fonts/', '../' * len(source.parent.parts) + 'fonts/'), encoding='utf-8')
    # Use the existing visual style with a neutral title slide for the optional chapter 0.
    (directory / '_revealjs/title-slide.html').write_text('''<section id="title-slide" class="portada-p">
<div class="portada-barra"></div><p class="portada-lado">CAPÍTULO 0</p>
<h1 class="title">$title$</h1>
$if(subtitle)$<p class="subtitle">$subtitle$</p>$endif$
$for(author)$<p class="author">$author$</p>$endfor$
</section>''', encoding='utf-8')
    (directory / '_quarto.yml').write_text(f'''project:
  type: default
  output-dir: _output/side-p
lang: es
title: {quoted(data['title'])}
author: {quoted(data.get('author', ''))}
format:
  revealjs:
    theme: [default, _revealjs/theme.scss]
    template-partials: [_revealjs/title-slide.html]
    include-in-header: _revealjs/fonts.html
    width: 1280
    height: 720
    slide-number: c/t
    transition: none
    center: false
    pdf-separate-fragments: false
''', encoding='utf-8')
    subprocess.run(['quarto', 'render', source.as_posix()],
                   cwd=directory, check=True)
    fonts = directory / '_output/side-p/fonts'
    fonts.mkdir(exist_ok=True)
    for font in (build / '_common/fonts').glob('Liberation*'):
        shutil.copy2(font, fonts / font.name)
    for license_file in (build / '_common/fonts').glob('LICENSE-Liberation*'):
        shutil.copy2(license_file, fonts / license_file.name)
    shutil.copytree(directory / '_output/side-p', output / 'introduction')


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest='command', required=True)
    create = commands.add_parser('new', help='Crear una carpeta con todo incluido')
    create.add_argument('folder', type=Path)
    create.add_argument('books', nargs='*')
    create.add_argument('--no-introduction', action='store_true', help='Omitir el capítulo 0')
    create.add_argument('--no-github-action', action='store_true', help='Omitir el workflow de GitHub Pages')
    action = commands.add_parser('github-action', help='Agregar el workflow a una selección existente')
    action.add_argument('folder', type=Path)
    listing = commands.add_parser('list', help='Listar capítulos, secciones y slides')
    listing.add_argument('books', nargs='*')
    build = commands.add_parser('build', help='Compilar una selección en su carpeta _site/')
    build.add_argument('folder', type=Path)
    args = parser.parse_args()
    try:
        if args.command == 'new':
            new_selection(args.folder.resolve(), args.books, not args.no_introduction, not args.no_github_action)
        elif args.command == 'github-action':
            write_github_action(args.folder.resolve())
        elif args.command == 'build':
            build_selection(args.folder.resolve())
        else:
            for book in book_names(args.books):
                for chapter in catalog(book):
                    print(f'\n{book}/{chapter["chapter"]}: {chapter["title"]} ({len(chapter["slides"])} slides)')
                    for slide in chapter['slides']:
                        print(f'  {slide["seccion"] or "(sin sección)"} / {slide["id"]}: {slide["titulo"]}')
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        parser.exit(1, f'Error: {error}\n' + (getattr(error, 'stderr', '') or ''))


if __name__ == '__main__':
    main()
