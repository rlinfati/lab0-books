"""Exporta la portada editable en PDF, PNG y SVG, sin dependencias de Python."""

from pathlib import Path
import subprocess


def main():
    libro = Path(__file__).resolve().parent.parent
    # El dibujo de la portada es una salida: se genera antes de exportar
    subprocess.run(["python3", "cover/generate-drawing.py"], cwd=libro, check=True)
    for extension in ("pdf", "png", "svg"):
        comando = ["quarto", "typst", "compile", "--root", ".",
                   "--font-path", "../_common/fonts"]
        if extension == "png":
            comando.extend(["--ppi", "120"])
        comando.extend([
            "cover/preview.typ",
            f"cover/cover.{extension}",
        ])
        subprocess.run(comando, cwd=libro, check=True)
        print(f"Generado: {libro / 'cover' / f'cover.{extension}'}")


if __name__ == "__main__":
    main()
