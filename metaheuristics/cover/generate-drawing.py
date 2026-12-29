"""Genera el dibujo de la portada, one-solution-to-a-better-one.svg (piezas en _common/cover/drawing.py).

El reparto de Collao Café, en sus coordenadas del capítulo 1: a la izquierda, el recorrido del vecino más
cercano (64 cuadras) con su tramo malo, 4-2; a la derecha, el óptimo (48 cuadras). Entre los dos, el
paisaje de las soluciones: una bolita que sale de un óptimo local y llega al mejor valle (esquemático).
El SVG es una salida: no se edita a mano.

Uso:  python3 cover/generate-drawing.py [archivo.svg]   (por defecto, junto a este script)
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "_common" / "cover"))
import drawing as d

LUGARES = {1: (5, 6), 2: (11, 10), 3: (9, 1), 4: (0, 1), 5: (2, 9), 6: (5, 9), 7: (7, 0), 8: (5, 3), 9: (4, 7)}
VECINO = [1, 9, 6, 5, 8, 7, 3, 4, 2, 1]
OPTIMO = [1, 8, 4, 7, 3, 2, 6, 5, 9, 1]


def largo(recorrido):
    return sum(abs(LUGARES[a][0] - LUGARES[b][0]) + abs(LUGARES[a][1] - LUGARES[b][1])
               for a, b in zip(recorrido, recorrido[1:]))


assert (largo(VECINO), largo(OPTIMO)) == (64, 48)


def plano(ox, oy, recorrido, color, destacado=None):
    escala = 34

    def p(i):
        return ox + escala*LUGARES[i][0], oy - escala*LUGARES[i][1]

    partes = ['<g>']
    for k in range(12):      # calles
        partes.append(d.linea([(ox + escala*k, oy + 17), (ox + escala*k, oy - 10*escala - 17)], d.MEDIO, 1.6))
    for k in range(11):
        partes.append(d.linea([(ox - 17, oy - escala*k), (ox + 11*escala + 17, oy - escala*k)], d.MEDIO, 1.6))
    for a, b in zip(recorrido, recorrido[1:]):
        if (a, b) == destacado:
            partes.append(d.linea([p(a), p(b)], d.NARANJA, 5, 'stroke-dasharray="12 10"'))
        else:
            partes.append(d.linea([p(a), p(b)], color, 5 if color == d.NARANJA else 3.4))
    for i in LUGARES:
        if i != 1:
            partes.append(d.circulo(*p(i), 11, d.CLARO, 3))
    x, y = p(1)              # la tostaduría
    partes.append(d.rectangulo(x - 15, y - 15, 30, 30, d.AZUL, 3, 4))
    partes.append(d.circulo(x, y, 5, '#FFFFFF'))
    return '\n'.join(partes + ['</g>'])


X0, X1 = 550, 1000


def altura(x):
    """Costo de cada solución: dos valles, el segundo más hondo."""
    t = (x - X0)/(X1 - X0)
    return 560 + 140*t + 60*math.cos(4*math.pi*t + 1.2)


def paisaje():
    xs = [X0 + 3*k for k in range((X1 - X0)//3 + 1)]
    perfil = [(x, altura(x)) for x in xs]
    # En SVG y crece hacia abajo: los valles son los máximos locales de y.
    valles = [(x, y) for (_, a), (x, y), (_, b) in zip(perfil, perfil[1:], perfil[2:]) if y >= a and y > b]
    cima = min((q for q in perfil if valles[0][0] < q[0] < valles[-1][0]), key=lambda q: q[1])
    (ax, ay), (bx, by) = valles[0], valles[-1]
    r = 17
    partes = ['<g id="paisaje">']
    partes.append(d.poligono(perfil + [(X1, 807), (X0, 807)], d.MEDIO, 0, 'stroke="none"'))
    partes.append(d.linea(perfil, grosor=3.4))
    partes.append(d.curva(f'M {ax+10} {ay-2*r-8} C {ax+40} {cima[1]-110}, {bx-40} {cima[1]-110}, {bx} {by-2*r-12}',
                          d.NARANJA, 4, 'stroke-dasharray="10 8" marker-end="url(#flecha-naranja)"'))
    partes.append(d.circulo(ax, ay - r - 2, r, '#FFFFFF', 3))
    partes.append(d.circulo(bx, by - r - 2, r, d.NARANJA, 3))
    return '\n'.join(partes + ['</g>'])


d.escribir(__file__, 'one-solution-to-a-better-one.svg', 'De una solución a una mejor',
           'Un recorrido de reparto con un tramo muy largo, una bolita que escapa de un valle a otro más hondo y el recorrido óptimo.',
           [plano(110, 790, VECINO, d.AZUL, (4, 2)), paisaje(), plano(1066, 790, OPTIMO, d.NARANJA)])
