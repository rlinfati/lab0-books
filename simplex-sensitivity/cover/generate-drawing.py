"""Genera el dibujo de la portada, model-to-solution.svg, sin dependencias.

Tres miradas del mismo caso (escritorios y estantes de Collao Maderas), de izquierda a derecha:
la región factible con el recorrido del simplex, la tabla simplex con su pivote y los precios de los
recursos (la dualidad) como etiquetas colgadas de las horas de corte, las horas de armado y los
tableros. Las columnas de las holguras de la tabla se unen a las etiquetas: los multiplicadores
de la fila z son los precios. El SVG es una salida: no se edita a mano.

Uso:  python3 cover/generate-drawing.py [archivo.svg]   (por defecto, junto a este script)
"""
import math
import sys
from pathlib import Path

AZUL = '#17354A'
NARANJA = '#D76A35'
SUAVE = '#F4C5A6'
CLARO = '#EDF2F5'
MEDIO = '#DCE7EC'
OSCURO = '#B9CFDA'


def puntos(lista):
    return ' '.join(f'{x:.2f},{y:.2f}' for x, y in lista)


def region():
    """Región factible del caso: 2x1 + x2 <= 40, x1 + 2x2 <= 50, 3x1 + 2x2 <= 80."""
    escala, ox, oy = 11, 125, 770

    def p(x1, x2):
        return ox + escala * x1, oy - escala * x2

    partes = ['<g id="region">']
    vertices = [p(0, 0), p(20, 0), p(10, 20), p(0, 25)]
    partes.append(f'<polygon points="{puntos(vertices)}" fill="{NARANJA}" fill-opacity=".32" stroke="none"/>')
    for a, b in (((-1, 42), (21.5, -3)),      # corte
                 ((-3, 26.5), (40, 5)),       # armado
                 ((-1, 41.5), (28, -2))):     # tableros
        (x1, y1), (x2, y2) = p(*a), p(*b)
        partes.append(f'<path d="M {x1:.2f} {y1:.2f} L {x2:.2f} {y2:.2f}" fill="none" stroke-width="2.5"/>')
    partes.append(f'<path d="M {ox-40} {oy} H {ox+455}" fill="none" stroke-width="2.5" marker-end="url(#flecha)"/>')
    partes.append(f'<path d="M {ox} 800 V 280" fill="none" stroke-width="2.5" marker-end="url(#flecha)"/>')
    # Recorrido del simplex primal: (0, 0) -> (20, 0) -> (10, 20), en arcos fuera de la región.
    (ax, ay), (bx, by), (cx, cy) = vertices[0], vertices[1], vertices[2]
    partes.append(
        f'<path d="M {ax+10} {ay+12} Q {(ax+bx)/2} {ay+70} {bx-10} {by+12}" fill="none" '
        f'stroke="{NARANJA}" stroke-width="4" stroke-dasharray="10 8" marker-end="url(#flecha-naranja)"/>')
    partes.append(
        f'<path d="M {bx+12} {by-12} Q {bx+40} {(by+cy)/2 - 40} {cx+16} {cy-6}" fill="none" '
        f'stroke="{NARANJA}" stroke-width="4" stroke-dasharray="10 8" marker-end="url(#flecha-naranja)"/>')
    partes.append(f'<g fill="{AZUL}" stroke="none">')
    for x, y in (vertices[0], vertices[1], vertices[3]):
        partes.append(f'<circle cx="{x}" cy="{y}" r="6"/>')
    partes.append('</g>')
    partes.append(f'<circle id="optimo" cx="{cx}" cy="{cy}" r="12" fill="{NARANJA}" stroke="none"/>')
    partes.append('</g>')
    return '\n'.join(partes)


# Tabla: columnas base, x1, x2, h1, h2, h3, lado derecho; filas encabezado, z y tres restricciones.
S = 1.15                                   # escala de la tabla
X0, ANCHOS = 610, [S*a for a in (56, 54, 54, 54, 54, 54, 70)]
FILAS = [(470 + S*y, S*h) for y, h in ((0, 36), (42, 46), (94, 46), (146, 46), (198, 46))]
FILA_PIVOTE, COLUMNA_PIVOTE = 3, 2          # fila de h2, columna de x2


def columna(k):
    x = X0 + sum(ANCHOS[:k])
    return x, ANCHOS[k]


def tabla():
    partes = ['<g id="tabla" stroke-width="2">']
    # Largo de la marca de cada celda (un número, sin texto): fijo, para que el dibujo no cambie.
    largos = [[30, 22, 22, 22, 22, 22, 40],
              [16, 10, 10, 24, 24, 10, 36],
              [16, 10, 10, 18, 22, 10, 22],
              [16, 10, 10, 22, 18, 10, 22],
              [16, 10, 10, 22, 22, 10, 22]]
    for i, (y, alto) in enumerate(FILAS):
        for k in range(len(ANCHOS)):
            x, ancho = columna(k)
            if i == 0:
                relleno = OSCURO
            elif i == FILA_PIVOTE and k == COLUMNA_PIVOTE:
                relleno = NARANJA
            elif i == FILA_PIVOTE or k == COLUMNA_PIVOTE:
                relleno = SUAVE
            elif i == 1 or k == 0:
                relleno = MEDIO
            else:
                relleno = CLARO
            partes.append(f'<rect x="{x+3}" y="{y}" width="{ancho-6}" height="{alto}" rx="5" fill="{relleno}"/>')
            largo = largos[i][k]
            color = '#FFFFFF' if relleno == NARANJA else AZUL
            partes.append(
                f'<path d="M {x + ancho/2 - largo/2:.1f} {y + alto/2:.1f} h {largo}" fill="none" '
                f'stroke="{color}" stroke-width="5" stroke-opacity="{1 if i == 0 else .55}"/>')
    partes.append('</g>')
    return '\n'.join(partes)


# Etiquetas de precio (agujero arriba): tamaño según el precio sombra; la de los tableros, vacía.
ETIQUETAS = [  # agujero (x, y), ancho, alto, giro, relleno, columna de la tabla
    ((1160, 478), 134, 182, -7, NARANJA, 3),    # corte, 50/3
    ((1318, 500), 96, 130, 5, NARANJA, 4),      # armado, 20/3
    ((1455, 516), 72, 96, -4, '#FFFFFF', 5),    # tableros, 0
]


def etiqueta(hx, hy, w, h, giro, relleno):
    forma = [(0, -0.22*w), (w/2, 0.12*w), (w/2, h - 0.22*w), (-w/2, h - 0.22*w), (-w/2, 0.12*w)]
    partes = [f'<g transform="translate({hx} {hy}) rotate({giro})">',
              f'<polygon points="{puntos(forma)}" fill="{relleno}" stroke-width="2.6"/>',
              f'<circle cx="0" cy="0" r="{0.07*w:.1f}" fill="#FFFFFF" stroke-width="2"/>']
    if relleno == NARANJA:
        for j, largo in enumerate((0.55, 0.35)):
            y = 0.30*w + j * 0.16*w
            partes.append(f'<path d="M {-largo*w/2:.1f} {y:.1f} h {largo*w:.1f}" fill="none" '
                          f'stroke="#FFFFFF" stroke-width="{0.05*w:.1f}"/>')
    else:
        partes.append(f'<path d="M -8 {0.32*w:.1f} h 16" fill="none" stroke-width="3"/>')
    partes.append('</g>')
    return '\n'.join(partes)


def reloj(cx, cy, r, sierra=False):
    partes = []
    if sierra:  # la hoja de una sierra detrás del reloj: horas de corte
        dientes = []
        for i in range(32):
            ang = math.pi * i / 16
            radio = r + 16 if i % 2 == 0 else r + 6
            dientes.append((cx + radio*math.cos(ang), cy + radio*math.sin(ang)))
        partes.append(f'<polygon points="{puntos(dientes)}" fill="{OSCURO}" stroke-width="2.4"/>')
    partes.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{CLARO}" stroke-width="3"/>')
    for i in range(12):
        ang = math.pi * i / 6
        a, b = r - 7, r - 2
        partes.append(f'<path d="M {cx + a*math.cos(ang):.1f} {cy + a*math.sin(ang):.1f} '
                      f'L {cx + b*math.cos(ang):.1f} {cy + b*math.sin(ang):.1f}" stroke-width="2"/>')
    partes.append(f'<path d="M {cx} {cy} L {cx} {cy - 0.65*r:.1f} M {cx} {cy} L {cx + 0.45*r:.1f} {cy + 0.2*r:.1f}" '
                  f'fill="none" stroke-width="3.4"/>')
    partes.append(f'<circle cx="{cx}" cy="{cy}" r="4" fill="{NARANJA}" stroke="none"/>')
    return '\n'.join(partes)


def tableros(ox, oy):
    """Tres tableros apilados, con la proyección oblicua del dibujo del primer cuaderno."""
    def p(x, y, z):
        return ox + x + .70*y, oy + .25*x - .40*y - z

    partes = []
    for n, (dx, z) in enumerate(((0, 0), (5, 13), (-3, 26))):
        x, y, X, Y, Z = dx, 0, dx + 74, 46, z + 11
        partes.append(f'<polygon points="{puntos([p(x,y,Z),p(X,y,Z),p(X,Y,Z),p(x,Y,Z)])}" fill="{CLARO}" stroke-width="2.4"/>')
        partes.append(f'<polygon points="{puntos([p(X,y,z),p(X,Y,z),p(X,Y,Z),p(X,y,Z)])}" fill="{OSCURO}" stroke-width="2.4"/>')
        partes.append(f'<polygon points="{puntos([p(x,y,z),p(X,y,z),p(X,y,Z),p(x,y,Z)])}" fill="{MEDIO}" stroke-width="2.4"/>')
    return '\n'.join(partes)


def precios():
    partes = ['<g id="precios">']
    # Sombras suaves bajo los recursos (elipses superpuestas, como en el primer cuaderno).
    for cx, cy, rx, ry in ((1160, 800, 80, 10), (1318, 786, 60, 9), (1470, 782, 70, 9)):
        for escala, opacidad in ((1, .035), (.84, .045), (.67, .055)):
            partes.append(f'<ellipse cx="{cx}" cy="{cy}" rx="{rx*escala:.1f}" ry="{ry*escala:.1f}" '
                          f'fill="{AZUL}" stroke="none" fill-opacity="{opacidad}"/>')
    # Hilos de cada etiqueta a su recurso.
    for (x1, y1), (x2, y2) in (((1170, 640), (1162, 664)), ((1324, 624), (1318, 680)), ((1458, 600), (1460, 700))):
        partes.append(f'<path d="M {x1} {y1} L {x2} {y2}" fill="none" stroke-width="2"/>')
    partes.append(reloj(1160, 724, 44, sierra=True))
    partes.append(reloj(1318, 726, 42))
    partes.append(tableros(1418, 762))
    for (hx, hy), w, h, giro, relleno, _ in ETIQUETAS:
        partes.append(etiqueta(hx, hy, w, h, giro, relleno))
    partes.append('</g>')
    return '\n'.join(partes)


def uniones():
    """De la región a la tabla, y de las columnas de las holguras a las etiquetas de precio."""
    partes = ['<g id="uniones" fill="none" stroke-width="1.6">']
    # El óptimo (10, 20) es la tabla final: una línea al borde izquierdo de la tabla.
    partes.append('<path d="M 250 545 C 380 500, 480 520, 602 545" stroke-dasharray="3 7"/>')
    for (hx, hy), *_, k in ETIQUETAS:
        x, ancho = columna(k)
        cx = x + ancho/2
        partes.append(f'<path d="M {cx} {FILAS[0][0] - 6} C {cx} {360 + 8*k}, {hx - 40} {hy - 120}, {hx} {hy - 8}" '
                      f'stroke-dasharray="3 7"/>')
    partes.append('</g>')
    return '\n'.join(partes)


def main():
    archivo = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name('model-to-solution.svg')
    cabecera = f'''<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="1024" viewBox="0 0 1536 1024" role="img" aria-labelledby="titulo descripcion">
  <title id="titulo">Del modelo a la solución</title>
  <desc id="descripcion">Tres miradas de un modelo lineal: la región factible con el recorrido del simplex, una tabla simplex con su pivote y etiquetas de precio colgadas de los recursos.</desc>
  <!-- Lienzo transparente. Dibujo generado por generate-drawing.py. -->
  <defs>
    <marker id="flecha" markerWidth="12" markerHeight="12" refX="10" refY="6" orient="auto" markerUnits="userSpaceOnUse">
      <path d="M 0 0 L 12 6 L 0 12 Z" fill="{AZUL}"/>
    </marker>
    <marker id="flecha-naranja" markerWidth="16" markerHeight="16" refX="12" refY="8" orient="auto" markerUnits="userSpaceOnUse">
      <path d="M 0 0 L 16 8 L 0 16 Z" fill="{NARANJA}"/>
    </marker>
  </defs>
  <g stroke="{AZUL}" stroke-width="3" stroke-linejoin="round" stroke-linecap="round">
'''
    archivo.write_text(cabecera + '\n'.join([uniones(), region(), tabla(), precios()]) + '\n  </g>\n</svg>\n')


if __name__ == '__main__':
    main()
