"""Genera el dibujo de la portada, integer-model-to-solution.svg (piezas en _common/cover/drawing.py).

De izquierda a derecha: los puntos de venta de Collao Servicios (capítulos 1 a 3), con la relajación
lineal, los puntos enteros, el óptimo de la relajación (7/2, 11/5) y el óptimo entero (2, 4); el árbol de
ramificación y acotamiento de ese modelo, de siete nodos; y tres rollos de 130 cm de Collao Textil
(capítulo 4) cortados con los patrones (2, 0, 1), (0, 2, 2) y (1, 2, 0). El SVG es una salida: no se
edita a mano.

Uso:  python3 cover/generate-drawing.py [archivo.svg]   (por defecto, junto a este script)
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "_common" / "cover"))
import drawing as d

def region():
    """8x1 + 5x2 <= 39, 6x1 + 5x2 <= 32; la rama 3 < x1 < 4 no contiene enteros y queda fuera."""
    escala, ox, oy = 66, 110, 790

    def p(x1, x2):
        return ox + escala*x1, oy - escala*x2

    def recorte(x):   # mayor x2 factible para un x1 dado
        return min((39 - 8*x)/5, (32 - 6*x)/5)

    partes = ['<g id="region">']
    partes.append(d.poligono([p(0, 0), p(3, 0), p(3, recorte(3)), p(0, recorte(0))], d.NARANJA, 0,
                             'fill-opacity=".32" stroke="none"'))
    partes.append(d.poligono([p(4, 0), p(39/8, 0), p(4, recorte(4))], d.NARANJA, 0, 'fill-opacity=".32" stroke="none"'))
    for x in (3, 4):
        partes.append(d.linea([p(x, 0), p(x, recorte(x))], d.NARANJA, 2.5, 'stroke-dasharray="8 7"'))
    partes.append(d.linea([p(1.05, (39 - 8*1.05)/5), p(5.1, (39 - 8*5.1)/5)]))
    partes.append(d.linea([p(-.4, (32 + 6*.4)/5), p(5.6, (32 - 6*5.6)/5)]))
    partes.append(d.linea([p(-.5, 0), p(6.2, 0)], extra='marker-end="url(#flecha)"'))
    partes.append(d.linea([p(0, -.5), p(0, 7.4)], extra='marker-end="url(#flecha)"'))
    for i in range(6):
        for j in range(7):
            if (i, j) == (2, 4):
                continue
            factible = 8*i + 5*j <= 39 and 6*i + 5*j <= 32
            partes.append(d.circulo(*p(i, j), 6 if factible else 3.5, d.AZUL if factible else d.OSCURO))
    partes.append(d.circulo(*p(3.5, 2.2), 9, '#FFFFFF', 3))
    partes.append(d.circulo(*p(2, 4), 13, d.NARANJA))
    return '\n'.join(partes + ['</g>'])


# Árbol del capítulo 2: 1 -> (2, 7), 2 -> (3, 4), 4 -> (5, 6). El nodo 5 da el óptimo.
NODOS = {1: (800, 400), 2: (705, 525), 7: (895, 525), 3: (620, 650), 4: (790, 650), 5: (710, 775), 6: (870, 775)}
RAMAS = [(1, 7), (2, 3), (4, 6), (1, 2), (2, 4), (4, 5)]
AL_OPTIMO = {1, 2, 4, 5}


def arbol():
    partes = ['<g id="arbol">']
    for a, b in RAMAS:
        activa = b in AL_OPTIMO
        partes.append(d.linea([NODOS[a], NODOS[b]], d.NARANJA if activa else d.AZUL, 6 if activa else 2.5))
    for n, (x, y) in NODOS.items():
        partes.append(d.circulo(x, y, 30, d.NARANJA if n == 5 else d.SUAVE if n in AL_OPTIMO else d.CLARO, 3))
        if n in (3, 6, 7):   # nodos podados
            partes.append(d.linea([(x - 24, y + 44), (x + 24, y + 44)], grosor=4))
    x, y = NODOS[5]
    partes.append(d.linea([(x - 12, y + 1), (x - 3, y + 10), (x + 13, y - 9)], '#FFFFFF', 5.5))
    return '\n'.join(partes + ['</g>'])


COLOR = {50: d.NARANJA, 35: d.SUAVE, 30: d.OSCURO}
PATRONES = [(50, 50, 30), (35, 35, 30, 30), (50, 35, 35)]   # suman 130, 130 y 120 cm


def rollo(x, y, patron):
    """Un rollo madre de 130 cm visto de lado: cada tramo es un rollo cortado; el resto, pérdida."""
    escala, r, k = 2.75, 46, 15           # px/cm, radio y semieje menor de las tapas
    partes = [d.sombra(x + 190, y + 60, 215, 11)]
    tramos = list(patron) + ([130 - sum(patron)] if sum(patron) < 130 else [])
    fin = x + sum(tramos)*escala + 9*(len(tramos) - 1)
    # De derecha a izquierda: la tapa izquierda de cada tramo queda a la vista sobre su cuerpo.
    for i in reversed(range(len(tramos))):
        ancho = tramos[i]*escala
        a = fin - ancho
        color = COLOR.get(tramos[i], '#FFFFFF')
        extra = '' if tramos[i] in COLOR else 'stroke-dasharray="5 6"'
        partes.append(f'<path d="M {a:.1f} {y-r} H {a+ancho:.1f} A {k} {r} 0 0 1 {a+ancho:.1f} {y+r} H {a:.1f} Z" '
                      f'fill="{color}" stroke-width="2.6" {extra}/>')
        partes.append(f'<ellipse cx="{a:.1f}" cy="{y}" rx="{k}" ry="{r}" fill="{color}" stroke-width="2.6" {extra}/>')
        fin = a - 9
    partes.append(f'<ellipse cx="{x}" cy="{y}" rx="{k*.62:.1f}" ry="{r*.62:.1f}" fill="#FFFFFF" stroke-width="2"/>')
    partes.append(f'<ellipse cx="{x}" cy="{y}" rx="{k*.28:.1f}" ry="{r*.28:.1f}" fill="{d.AZUL}" stroke="none"/>')
    return '\n'.join(partes)


def rollos():
    return '\n'.join(['<g id="rollos">'] + [rollo(1050, 450 + 145*i, patron) for i, patron in enumerate(PATRONES)] + ['</g>'])


def uniones():
    """El óptimo de la relajación es la raíz del árbol; los patrones son las columnas que se agregan a su relajación."""
    return '\n'.join(['<g id="uniones">',
                      d.curva('M 352 632 C 470 440, 600 380, 762 398'),
                      d.curva('M 838 392 C 900 350, 985 360, 1028 436'), '</g>'])


d.escribir(__file__, 'integer-model-to-solution.svg', 'Del modelo entero a la solución',
           'Una región con puntos enteros, un árbol de ramificación con el camino al óptimo y rollos cortados según tres patrones.',
           [uniones(), region(), arbol(), rollos()])
