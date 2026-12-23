"""Genera el dibujo de la portada, reality-to-equations.svg, sin dependencias.

A la izquierda, la escena industrial con una proyección oblicua común; a la derecha, el modelo
(región factible y óptimo) como geometría SVG explícita. El SVG es una salida: no se edita a mano.

Uso:  python3 cover/generate-drawing.py [archivo.svg]   (por defecto, junto a este script)
"""
import sys
from pathlib import Path
from xml.sax.saxutils import escape

AZUL = '#17354A'
NARANJA = '#D76A35'
CLARO = '#EDF2F5'
MEDIO = '#DCE7EC'
OSCURO = '#B9CFDA'


def escena():
    partes = []

    def poligono(puntos, color, trazo=AZUL, grosor=2.6):
        pts = ' '.join(f'{x:.2f},{y:.2f}' for x, y in puntos)
        partes.append(f'<polygon points="{pts}" fill="{color}" stroke="{trazo}" stroke-width="{grosor}"/>')

    def linea(puntos, color=AZUL, grosor=2.2):
        pts = ' '.join(f'{x:.2f},{y:.2f}' for x, y in puntos)
        partes.append(f'<polyline points="{pts}" fill="none" stroke="{color}" stroke-width="{grosor}"/>')

    def proyeccion(ox, oy):
        # Los tres ejes se comparten por todos los objetos.
        return lambda x, y, z: (ox + x + .70*y, oy + .25*x - .40*y - z)

    def cara(p, vertices, color):
        poligono([p(*v) for v in vertices], color)

    def caja(p, x, y, z, ancho, fondo, alto, colores=(CLARO, MEDIO, OSCURO)):
        X, Y, Z = x+ancho, y+fondo, z+alto
        cara(p, [(x,y,Z),(X,y,Z),(X,Y,Z),(x,Y,Z)], colores[0])
        cara(p, [(X,y,z),(X,Y,z),(X,Y,Z),(X,y,Z)], colores[2])
        cara(p, [(x,y,z),(X,y,z),(X,y,Z),(x,y,Z)], colores[1])

    def grupo(nombre):
        partes.append(f'<g id="{escape(nombre)}">')

    def cerrar():
        partes.append('</g>')

    grupo('sombras')
    # Elipses translúcidas superpuestas: suavidad sin filtros ni mapas de bits.
    for cx, cy, rx, ry, angulo in (
        (284, 674, 195, 23, 14),
        (303, 751, 125, 17, 14),
        (559, 744, 116, 18, 14),
        (65, 692, 26, 6, 0),
        (110, 732, 20, 5, 0),
    ):
        for escala, opacidad in ((1, .035), (.84, .045), (.67, .055)):
            partes.append(
                f'<ellipse cx="{cx}" cy="{cy}" rx="{rx*escala:.2f}" '
                f'ry="{ry*escala:.2f}" fill="{AZUL}" stroke="none" '
                f'fill-opacity="{opacidad}" transform="rotate({angulo} {cx} {cy})"/>'
            )
    cerrar()

    grupo('planta')
    p = proyeccion(110, 650)
    # Chimenea, detrás de la nave.
    caja(p, 24, 75, 130, 27, 27, 150)
    caja(p, 24, 75, 245, 27, 27, 17, (NARANJA, NARANJA, NARANJA))
    # Testero derecho y tres paños de cubierta paralelos.
    cara(p, [(270,0,0),(270,115,0),(270,115,200),(270,0,200)], OSCURO)
    for x in (90,180):
        cara(p, [(x,0,170),(x,115,170),(x,115,200),(x,0,200)], MEDIO)
    for inicio in (0,90,180):
        cara(p, [(inicio,0,170),(inicio+90,0,200),(inicio+90,115,200),(inicio,115,170)], '#F4C5A6')
    fachada = [(0,0,0),(270,0,0),(270,0,200),(180,0,170),(180,0,200),(90,0,170),(90,0,200),(0,0,170)]
    cara(p, fachada, CLARO)
    for x in (22,94,166):
        cara(p, [(x,0,105),(x+60,0,105),(x+60,0,125),(x,0,125)], OSCURO)
    cara(p, [(214,0,0),(250,0,0),(250,0,72),(214,0,72)], AZUL)
    cerrar()

    grupo('arboles')
    # Dos árboles de copa simple, situados junto a la planta.
    for x,y,tamano in ((65,690,1.0),(110,730,.72)):
        partes.append(f'<g transform="translate({x} {y}) scale({tamano})">')
        partes.append(f'<path d="M 0 -32 C -36 -32 -35 -65 -20 -74 C -23 -105 18 -113 25 -83 C 49 -72 36 -37 0 -32 Z" fill="{OSCURO}" stroke="{AZUL}" stroke-width="2.6"/>')
        linea([(0,0),(0,-75)])
        linea([(0,-39),(-13,-55)])
        linea([(0,-51),(14,-67)])
        cerrar()
    cerrar()

    grupo('productos')
    p = proyeccion(185, 735)
    # Un pallet y una fila de tres cajas idénticas.
    for x in (5,85,165):
        caja(p, x, 5, 0, 18, 48, 9, (NARANJA,NARANJA,NARANJA))
    caja(p, 0, 0, 9, 190, 64, 7, (NARANJA,NARANJA,NARANJA))
    for x in (8,71,134):
        caja(p, x, 8, 16, 48, 44, 48)
        linea([p(x+24,8,64),p(x+24,52,64)], NARANJA)
        linea([p(x+24,8,64),p(x+24,8,49)], NARANJA)
    cerrar()

    grupo('camion')
    p = proyeccion(448, 720)
    # Chasis; caja de carga y cabina comparten ejes y plano de apoyo.
    caja(p, 0, 0, 25, 184, 59, 9, (AZUL,AZUL,AZUL))
    caja(p, 0, 0, 34, 119, 59, 82)
    cara(p, [(123,0,34),(182,0,34),(182,0,63),(164,0,96),(123,0,96)], NARANJA)
    cara(p, [(182,0,34),(182,59,34),(182,59,63),(182,0,63)], '#B65229')
    cara(p, [(123,0,96),(164,0,96),(164,59,96),(123,59,96)], '#E89462')
    cara(p, [(164,0,96),(182,0,63),(182,59,63),(164,59,96)], OSCURO)
    # Ventanilla lateral y parabrisas, contenidos en sus planos.
    cara(p, [(132,0,67),(170,0,67),(158,0,88),(132,0,88)], OSCURO)
    cara(p, [(168,6,89),(178,6,69),(178,53,69),(168,53,89)], '#8FAFBE')
    linea([p(131,0,57),p(140,0,57)])
    linea([p(182,8,43),p(182,20,43)], '#F4C5A6', 4)
    linea([p(182,40,43),p(182,52,43)], '#F4C5A6', 4)
    # Dos ruedas visibles, alineadas y apoyadas en el mismo suelo.
    for x in (29,154):
        cx,cy=p(x,-2,15)
        partes.append(f'<ellipse cx="{cx}" cy="{cy}" rx="12" ry="17" fill="{AZUL}" stroke="{AZUL}" stroke-width="2"/>')
        partes.append(f'<ellipse cx="{cx}" cy="{cy}" rx="5" ry="8" fill="{OSCURO}"/>')
    cerrar()
    return '\n'.join(partes)


# El modelo de la derecha: región factible x >= 0, y >= 0, x + y <= 8, x + 3y <= 15 y el óptimo
# de 2x + 3y, en coordenadas SVG explícitas.
MODELO = '''    <!-- Región factible exacta en coordenadas matemáticas:
         x >= 0, y >= 0, x + y <= 8, x + 3y <= 15.
         Escala: 35 px/unidad; origen SVG (1100, 720).
         Vértices (0,0), (8,0), (4.5,3.5), (0,5).
         El vértice naranja maximiza 2x + 3y. -->
    <g id="modelo" stroke-width="2.5" transform="translate(1020 750) scale(1.22) translate(-1100 -720)">
      <path id="region-factible" d="M 1100 720 L 1380 720 L 1257.5 597.5 L 1100 545 Z" fill="#D76A35" fill-opacity=".32" stroke="none"/>
      <path id="restriccion-1" d="M 1030 370 L 1415 755" fill="none"/>
      <path id="restriccion-2" d="M 1030 521.667 L 1478 671" fill="none"/>
      <path id="eje-x" d="M 1035 720 H 1500" fill="none" marker-end="url(#flecha)"/>
      <path id="eje-y" d="M 1100 770 V 310" fill="none" marker-end="url(#flecha)"/>
      <g fill="#17354A" stroke="none">
        <circle cx="1100" cy="720" r="6"/>
        <circle cx="1380" cy="720" r="6"/>
        <circle cx="1100" cy="545" r="6"/>
      </g>
      <circle id="optimo" cx="1257.5" cy="597.5" r="12" fill="#D76A35" stroke="none"/>
    </g>
  </g>
</svg>
'''


def main():
    archivo = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name('reality-to-equations.svg')
    cabecera = '''<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="1024" viewBox="0 0 1536 1024" role="img" aria-labelledby="titulo descripcion">
  <title id="titulo">De la realidad a las ecuaciones</title>
  <desc id="descripcion">Una fábrica en perspectiva diagonal, dos árboles, tres cajas sobre un pallet y un camión conducen a un modelo de optimización lineal.</desc>
  <!-- Lienzo transparente. Escena generada por generate-drawing.py.
       Proyección común: X = origen_x + x + 0.70 y;
                         Y = origen_y + 0.25 x - 0.40 y - z. -->
  <defs>
    <marker id="flecha" markerWidth="12" markerHeight="12" refX="10" refY="6" orient="auto" markerUnits="userSpaceOnUse">
      <path d="M 0 0 L 12 6 L 0 12 Z" fill="#17354A"/>
    </marker>
  </defs>
  <g stroke="#17354A" stroke-width="3" stroke-linejoin="round" stroke-linecap="round">
'''
    transicion = '''
    <!-- Prolongaciones de las aristas de la fábrica hacia el modelo.
         Se dibujan detrás de la escena para respetar las oclusiones. -->
    <g id="transicion" fill="none" stroke-width="1.5">
      <g stroke="#A6BFCC" stroke-width="1">
        <path d="M 765 435 V 710 M 900 490 V 710"/>
      </g>
      <path d="M 460.5 471.5 L 765 435 L 900 490 L 1020 536.5"/>
      <path d="M 460.5 550 L 765 510 L 900 600 L 1020 670"/>
      <path d="M 460.5 671.5 L 765 710 L 900 710 L 1020 750"/>
      <g fill="#17354A" stroke="none">
        <circle cx="765" cy="435" r="3.5"/>
        <circle cx="765" cy="510" r="3.5"/>
        <circle cx="765" cy="710" r="3.5"/>
        <circle cx="900" cy="490" r="3.5"/>
        <circle cx="900" cy="600" r="3.5"/>
        <circle cx="900" cy="710" r="3.5"/>
      </g>
    </g>
'''
    industrial = '<g id="escena-industrial">' + escena() + '</g>'
    archivo.write_text(cabecera + transicion + industrial + MODELO)


if __name__ == '__main__':
    main()
