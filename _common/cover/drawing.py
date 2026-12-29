"""Piezas comunes de los dibujos de portada (<libro>/cover/generate-drawing.py), sin dependencias.

Cada función devuelve un trozo de SVG. Colores, grosores y proyección oblicua son los de los dos
primeros libros, para que las portadas se vean como una colección.
"""
import sys
from pathlib import Path

AZUL = '#17354A'
NARANJA = '#D76A35'
NARANJA_OSCURO = '#B65229'
SUAVE = '#F4C5A6'
CLARO = '#EDF2F5'
MEDIO = '#DCE7EC'
OSCURO = '#B9CFDA'
AZULES = (CLARO, MEDIO, OSCURO)                       # cara superior, frente y costado
NARANJAS = ('#E89462', NARANJA, NARANJA_OSCURO)


def poligono(vertices, relleno, grosor=2.6, extra=''):
    lista = ' '.join(f'{x:.2f},{y:.2f}' for x, y in vertices)
    return f'<polygon points="{lista}" fill="{relleno}" stroke-width="{grosor}" {extra}/>'


def linea(vertices, color=AZUL, grosor=2.5, extra=''):
    lista = ' '.join(f'{x:.2f},{y:.2f}' for x, y in vertices)
    return f'<polyline points="{lista}" fill="none" stroke="{color}" stroke-width="{grosor}" {extra}/>'


def curva(d, color=AZUL, grosor=1.6, extra='stroke-dasharray="3 7"'):
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{grosor}" {extra}/>'


def circulo(x, y, r, relleno, grosor=0):
    trazo = f'stroke-width="{grosor}"' if grosor else 'stroke="none"'
    return f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{r}" fill="{relleno}" {trazo}/>'


def rectangulo(x, y, ancho, alto, relleno, grosor=2, radio=5):
    return (f'<rect x="{x:.2f}" y="{y:.2f}" width="{ancho:.2f}" height="{alto:.2f}" rx="{radio}" '
            f'fill="{relleno}" stroke-width="{grosor}"/>')


def sombra(cx, cy, rx, ry, angulo=0):
    """Elipses translúcidas superpuestas: suavidad sin filtros ni mapas de bits."""
    return '\n'.join(
        f'<ellipse cx="{cx}" cy="{cy}" rx="{rx*e:.1f}" ry="{ry*e:.1f}" fill="{AZUL}" stroke="none" '
        f'fill-opacity="{o}" transform="rotate({angulo} {cx} {cy})"/>'
        for e, o in ((1, .035), (.84, .045), (.67, .055)))


def proyeccion(ox, oy, escala=1):
    """Proyección oblicua común: x hacia la derecha, y hacia el fondo, z hacia arriba."""
    return lambda x, y, z: (ox + escala*(x + .70*y), oy + escala*(.25*x - .40*y - z))


def cara(p, vertices, relleno, grosor=2.6):
    return poligono([p(*v) for v in vertices], relleno, grosor)


def caja(p, x, y, z, ancho, fondo, alto, colores=AZULES, grosor=2.6):
    X, Y, Z = x + ancho, y + fondo, z + alto
    return '\n'.join((
        cara(p, [(x, y, Z), (X, y, Z), (X, Y, Z), (x, Y, Z)], colores[0], grosor),
        cara(p, [(X, y, z), (X, Y, z), (X, Y, Z), (X, y, Z)], colores[2], grosor),
        cara(p, [(x, y, z), (X, y, z), (X, y, Z), (x, y, Z)], colores[1], grosor)))


def escribir(script, nombre, titulo, descripcion, partes):
    """Escribe el SVG junto al script, o en el archivo que se indique en la línea de comandos."""
    archivo = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(script).with_name(nombre)
    archivo.write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="1024" viewBox="0 0 1536 1024" role="img" aria-labelledby="titulo descripcion">
  <title id="titulo">{titulo}</title>
  <desc id="descripcion">{descripcion}</desc>
  <!-- Lienzo transparente. Dibujo generado por generate-drawing.py. -->
  <defs>
    <marker id="flecha" markerWidth="12" markerHeight="12" refX="10" refY="6" orient="auto" markerUnits="userSpaceOnUse">
      <path d="M 0 0 L 12 6 L 0 12 Z" fill="{AZUL}"/>
    </marker>
    <marker id="flecha-naranja" markerWidth="20" markerHeight="20" refX="16" refY="10" orient="auto" markerUnits="userSpaceOnUse">
      <path d="M 0 0 L 20 10 L 0 20 Z" fill="{NARANJA}"/>
    </marker>
  </defs>
  <g stroke="{AZUL}" stroke-width="3" stroke-linejoin="round" stroke-linecap="round">
''' + '\n'.join(partes) + '\n  </g>\n</svg>\n', encoding='utf-8')
