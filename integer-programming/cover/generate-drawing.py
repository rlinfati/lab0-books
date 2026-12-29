"""Genera el dibujo de la portada, decisions-to-integer-model.svg (piezas en _common/cover/drawing.py).

Cinco decisiones de sí o no, (0, 1, 0, 1, 0), leídas de dos maneras. A la izquierda, el camión de 10
pallets del capítulo 4: lleva los pedidos 2 y 4, de 6 y 4 pallets. A la derecha, las bodegas de Collao
Retail del capítulo 6: abren los lugares 2 y 4, y cada zona se une a la suya (2-mediana); el plano es
esquemático. El SVG es una salida: no se edita a mano.

Uso:  python3 cover/generate-drawing.py [archivo.svg]   (por defecto, junto a este script)
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "_common" / "cover"))
import drawing as d

DECISIONES = [0, 1, 0, 1, 0]
PALLETS = [2, 6, 5, 4, 6]
INTERRUPTORES = [(690, 400 + 88*k) for k in range(5)]    # esquina superior izquierda
ANCHO, ALTO = 112, 56


def interruptores():
    partes = ['<g id="decisiones">']
    for (x, y), si in zip(INTERRUPTORES, DECISIONES):
        partes.append(d.rectangulo(x, y, ANCHO, ALTO, d.NARANJA if si else d.MEDIO, 3, ALTO/2))
        partes.append(d.circulo(x + (ANCHO - ALTO/2 if si else ALTO/2), y + ALTO/2, 20, '#FFFFFF', 2.6))
    return '\n'.join(partes + ['</g>'])


def pedido(p, x, pallets, colores):
    """Pallets de un pedido, en dos hileras (y) de una altura."""
    partes = []
    for k in reversed(range(pallets)):
        columna, fila = divmod(k, 2)
        partes.append((columna, -fila, d.caja(p, x + 43*columna, 40*fila, 0, 38, 35, 40, colores, 2.2)))
    return '\n'.join(texto for *_, texto in sorted(partes, key=lambda t: t[:2]))


def camion():
    p = d.proyeccion(95, 545)
    partes = ['<g id="camion">', d.sombra(270, 655, 235, 24, 14)]
    partes.append(d.caja(p, 0, -4, -16, 318, 88, 12, (d.OSCURO, d.AZUL, d.AZUL)))
    # Cinco columnas de dos pallets: el pedido 2 ocupa tres y el pedido 4, dos.
    q = d.proyeccion(*p(4, 0, -4))
    partes.append(pedido(q, 0, PALLETS[1], d.NARANJAS))
    partes.append(pedido(q, 43*3, PALLETS[3], (d.SUAVE, '#EDAE86', d.NARANJA)))
    # Cabina
    c = lambda x, y, z: p(x + 236, y - 4, z - 16)
    partes.append(d.cara(c, [(0, 0, 0), (84, 0, 0), (84, 0, 46), (62, 0, 92), (0, 0, 92)], d.CLARO))
    partes.append(d.cara(c, [(84, 0, 0), (84, 88, 0), (84, 88, 46), (84, 0, 46)], d.OSCURO))
    partes.append(d.cara(c, [(62, 0, 92), (84, 0, 46), (84, 88, 46), (62, 88, 92)], '#8FAFBE'))
    partes.append(d.cara(c, [(0, 0, 92), (62, 0, 92), (62, 88, 92), (0, 88, 92)], '#FFFFFF'))
    partes.append(d.cara(c, [(14, 0, 48), (68, 0, 48), (54, 0, 80), (14, 0, 80)], d.OSCURO))
    for x in (42, 92, 284):
        cx, cy = p(x, -6, -20)
        partes.append(f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="17" ry="22" fill="{d.AZUL}"/>')
        partes.append(f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="7" ry="10" fill="{d.OSCURO}" stroke="none"/>')
    return '\n'.join(partes + ['</g>'])


def en_el_suelo():
    """Los pedidos 1, 3 y 5 no se cargan."""
    partes = ['<g id="no-cargados">']
    for (ox, oy), j in zip(SUELO, (0, 2, 4)):
        partes.append(pedido(d.proyeccion(ox, oy, .8), 0, PALLETS[j], d.AZULES))
    return '\n'.join(partes + ['</g>'])


SUELO = [(60, 740), (215, 780), (405, 830)]
# Plano esquemático: lugares candidatos y zonas (radio según la demanda, t/mes)
LUGARES = [(1165, 725), (1080, 545), (1230, 430), (1330, 640), (1035, 770)]
ZONAS = [((1300, 800), 50), ((985, 455), 60), ((1410, 745), 55), ((1065, 400), 15),
         ((1375, 500), 60), ((1450, 605), 60), ((965, 640), 25)]
BODEGA = [4, 2, 4, 2, 4, 4, 2]


def bodega(x, y, abierta):
    p = d.proyeccion(x - 38, y + 22, .62)
    pared, costado, techo = (d.NARANJA, d.NARANJA_OSCURO, d.SUAVE) if abierta else (d.CLARO, d.MEDIO, '#FFFFFF')
    partes = [d.cara(p, [(90, 0, 0), (90, 60, 0), (90, 60, 55), (90, 0, 55)], costado),
              d.cara(p, [(0, 0, 55), (45, 0, 82), (45, 60, 82), (0, 60, 55)], techo),
              d.cara(p, [(45, 0, 82), (90, 0, 55), (90, 60, 55), (45, 60, 82)], techo),
              d.cara(p, [(0, 0, 0), (90, 0, 0), (90, 0, 55), (45, 0, 82), (0, 0, 55)], pared),
              d.cara(p, [(28, 0, 0), (62, 0, 0), (62, 0, 36), (28, 0, 36)], d.AZUL if abierta else d.OSCURO)]
    return '\n'.join(partes)


def plano():
    partes = ['<g id="bodegas">']
    for (centro, _), j in zip(ZONAS, BODEGA):
        partes.append(d.linea([centro, LUGARES[j-1]], d.NARANJA, 3.4))
    for (x, y), demanda in ZONAS:
        partes.append(d.circulo(x, y, round(6 + demanda*.2, 1), d.OSCURO, 2.6))
    for (x, y), si in zip(LUGARES, DECISIONES):
        partes.append(bodega(x, y, si))
    return '\n'.join(partes + ['</g>'])


def uniones():
    """Cada «sí» se une al pedido que se carga y a la bodega que se abre."""
    partes = ['<g id="uniones">']
    for k, cargado in ((1, (205, 478)), (3, (312, 510))):
        x, y = INTERRUPTORES[k]
        y += ALTO/2
        lx, ly = LUGARES[k]
        partes.append(d.curva(f'M {x-10} {y} C {x-130} {y - 130}, {cargado[0]+70} {cargado[1]-120}, {cargado[0]} {cargado[1]}'))
        partes.append(d.curva(f'M {x+ANCHO+10} {y} C {x+ANCHO+90} {y}, {lx-130} {ly}, {lx-46} {ly}'))
    return '\n'.join(partes + ['</g>'])


d.escribir(__file__, 'decisions-to-integer-model.svg', 'De las decisiones al modelo entero',
           'Cinco interruptores de sí o no deciden qué pedidos lleva un camión y qué bodegas se abren en un plano.',
           [uniones(), en_el_suelo(), camion(), interruptores(), plano()])
