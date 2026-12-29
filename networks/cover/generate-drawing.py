"""Genera el dibujo de la portada, nodes-to-solution.svg (piezas en _common/cover/drawing.py).

El reparto de pan amasado del capítulo 4: la panadería (nodo 1), los seis cruces, los catorce tramos
y la tienda (nodo 8). En naranja, el camino mínimo 1-4-3-6-5-7-8, de 21 minutos. El SVG es una
salida: no se edita a mano.

Uso:  python3 cover/generate-drawing.py [archivo.svg]   (por defecto, junto a este script)
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "_common" / "cover"))
import drawing as d

NODOS = {1: (330, 650), 2: (520, 400), 3: (640, 590), 4: (500, 800),
         5: (930, 450), 6: (850, 740), 7: (1090, 690), 8: (1215, 560)}
ARCOS = [(1, 2), (1, 3), (1, 4), (2, 5), (3, 2), (3, 5), (3, 6),
         (4, 3), (4, 6), (5, 7), (5, 8), (6, 5), (6, 7), (7, 8)]
CAMINO = [1, 4, 3, 6, 5, 7, 8]
RADIO = 20


def red():
    en_camino = set(zip(CAMINO, CAMINO[1:]))
    partes = ['<g id="red">']
    for arco in sorted(ARCOS, key=lambda a: a in en_camino):   # el camino, encima
        (x1, y1), (x2, y2) = NODOS[arco[0]], NODOS[arco[1]]
        largo = math.hypot(x2 - x1, y2 - y1)
        ux, uy = (x2 - x1)/largo, (y2 - y1)/largo
        r = RADIO + 5
        extremos = [(x1 + r*ux, y1 + r*uy), (x2 - r*ux, y2 - r*uy)]
        if arco in en_camino:
            partes.append(d.linea(extremos, d.NARANJA, 6, 'marker-end="url(#flecha-naranja)"'))
        else:
            partes.append(d.linea(extremos, extra='marker-end="url(#flecha)"'))
    for i, (x, y) in NODOS.items():
        partes.append(d.circulo(x, y, RADIO, d.NARANJA if i in CAMINO else d.CLARO, 3))
        if i in (1, 8):
            partes.append(d.circulo(x, y, 7, '#FFFFFF'))
    return '\n'.join(partes + ['</g>'])


def panaderia():
    """Horno con chimenea, techo a dos aguas y una puerta con arco."""
    p = d.proyeccion(70, 640)
    partes = ['<g id="panaderia">', d.sombra(185, 690, 165, 20, 14)]
    partes.append(d.caja(p, 120, 55, 90, 24, 22, 95))
    partes.append(d.caja(p, 118, 53, 185, 28, 26, 13, d.NARANJAS))
    partes.append(d.cara(p, [(170, 0, 0), (170, 90, 0), (170, 90, 100), (170, 45, 145), (170, 0, 100)], d.OSCURO))
    partes.append(d.cara(p, [(0, 0, 100), (170, 0, 100), (170, 45, 145), (0, 45, 145)], d.SUAVE))
    partes.append(d.cara(p, [(0, 0, 0), (170, 0, 0), (170, 0, 100), (0, 0, 100)], d.CLARO))
    partes.append(d.cara(p, [(112, 0, 0), (148, 0, 0), (148, 0, 56), (139, 0, 67), (121, 0, 67), (112, 0, 56)], d.AZUL))
    partes.append(d.cara(p, [(18, 0, 34), (90, 0, 34), (90, 0, 72), (18, 0, 72)], d.OSCURO))
    for x in (30, 54, 78):   # panes en la vitrina
        cx, cy = p(x, 0, 41)
        partes.append(f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="10" ry="7" fill="{d.NARANJA}" stroke-width="1.8" '
                      f'transform="rotate(14 {cx:.1f} {cy:.1f})"/>')
    return '\n'.join(partes + ['</g>'])


def tienda():
    """Tienda con toldo a rayas."""
    p = d.proyeccion(1275, 560)
    partes = ['<g id="tienda">', d.sombra(1385, 612, 150, 19, 14)]
    partes.append(d.caja(p, 0, 0, 0, 160, 80, 118))
    partes.append(d.cara(p, [(14, 0, 12), (92, 0, 12), (92, 0, 66), (14, 0, 66)], d.OSCURO))
    partes.append(d.cara(p, [(108, 0, 0), (144, 0, 0), (144, 0, 66), (108, 0, 66)], d.AZUL))
    for k in range(6):
        a, b = -4 + 28*k, 24 + 28*k
        partes.append(d.cara(p, [(a, 0, 96), (b, 0, 96), (b, -30, 66), (a, -30, 66)],
                             d.NARANJA if k % 2 == 0 else '#FFFFFF', 2.2))
    return '\n'.join(partes + ['</g>'])


d.escribir(__file__, 'nodes-to-solution.svg', 'De los nodos a la solución',
           'Una panadería y una tienda unidas por una red de cruces, con el camino más corto destacado.',
           [panaderia(), tienda(), red()])
