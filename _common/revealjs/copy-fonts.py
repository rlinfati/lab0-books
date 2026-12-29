"""Copia las fuentes Liberation de ../_common/fonts a _output/side-p/fonts/ para las slides.

Lo llama Quarto al terminar `quarto render --profile p` (post-render).
Las declara _revealjs/fonts.html (@font-face con rutas ../fonts/). Solo biblioteca estándar.
"""
import pathlib
import shutil

ORIGEN = pathlib.Path("../_common/fonts").resolve()
DESTINO = pathlib.Path("_output/side-p/fonts").resolve()
DESTINO.mkdir(parents=True, exist_ok=True)
for archivo in sorted(ORIGEN.glob("Liberation*.ttf")) + sorted(ORIGEN.glob("LICENSE-Liberation*")):
    shutil.copy2(archivo, DESTINO / archivo.name)
print(f"copy-fonts: fuentes Liberation en {DESTINO.relative_to(pathlib.Path.cwd())}")
