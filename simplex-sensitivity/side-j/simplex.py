# simplex.py — tablas simplex para los notebooks del lado J de «Del modelo a la solución»
# (Colección de Libros de Investigación Operativa). © 2027 Rodrigo Linfati · Licencia CC BY-NC-SA 4.0.
#
# Es la única excepción a la regla «código lineal, sin funciones ni clases» del lado J: los
# notebooks de modelos se escriben con Pyomo, y estas funciones solo muestran e iteran las tablas
# simplex del libro, con aritmética exacta (fracciones). Los notebooks lo importan con
# `import simplex` (desde ../, o descargado en Colab). Las mismas funciones están en simplex.jl.
#
# Convención del libro (capítulo 2): la tabla MAXIMIZA. La primera fila es la de z (o la de -z, si
# el modelo es un mínimo resuelto como el máximo de -z) y trae los costos reducidos: un número
# negativo indica una variable que puede mejorar z. La última columna es el lado derecho.

import fractions


class Tabla:
    """Una tabla simplex: T tiene la fila z (la primera) y una fila por restricción; una columna
    por variable y, al final, el lado derecho. base[i] es la variable básica de la fila i + 1."""

    def __init__(self, T, base, nombres, fila_z):
        self.T = T
        self.base = base
        self.nombres = nombres
        self.fila_z = fila_z


def tabla_inicial(c, A, b, variables, holguras=None, fila_z="z"):
    """Tabla inicial de max c'x con A x <= b y x >= 0, con una holgura por restricción como base.
    b puede tener negativos (para el simplex dual). Un mínimo se escribe como el máximo de -c, con
    fila_z="-z". Una restricción >= se escribe multiplicada por -1 (capítulo 1)."""
    m, n = len(A), len(c)
    if holguras is None:
        holguras = ["h" + str(i + 1) for i in range(m)]
    F = fractions.Fraction
    T = [[-F(v) for v in c] + [F(0)] * m + [F(0)]]
    for i in range(m):
        T.append([F(v) for v in A[i]] + [F(1) if k == i else F(0) for k in range(m)] + [F(b[i])])
    return Tabla(T, list(range(n, n + m)), list(variables) + list(holguras), fila_z)


def texto(v):
    return str(v.numerator) if v.denominator == 1 else str(v.numerator) + "/" + str(v.denominator)


def entre(v):
    # dentro de un cociente, una fracción va entre paréntesis: 20 / (1/2)
    return texto(v) if v.denominator == 1 else "(" + texto(v) + ")"


def mostrar(t):
    """Muestra la tabla, con fracciones exactas."""
    ancho = max(8, max(len(texto(v)) for fila in t.T for v in fila) + 2, max(len(s) for s in t.nombres) + 2)
    print("Base".ljust(6) + "".join(s.rjust(ancho) for s in t.nombres) + "Lado derecho".rjust(14))
    filas = [t.fila_z] + [t.nombres[j] for j in t.base]
    for i, fila in enumerate(t.T):
        print(filas[i].ljust(6) + "".join(texto(v).rjust(ancho) for v in fila[:-1]) + texto(fila[-1]).rjust(14))
        if i == 0:
            print("-" * (6 + ancho * len(t.nombres) + 14))
    print()


def columna(t, v):
    return v if isinstance(v, int) else t.nombres.index(v)


def pivotear(t, fila, entra):
    """fila: fila de restricción (1 = la primera bajo la fila z) cuya básica sale;
    entra: la variable que entra (su nombre o su número de columna, desde 0)."""
    q = columna(t, entra)
    r = fila
    p = t.T[r][q]
    t.T[r] = [v / p for v in t.T[r]]                    # la fila pivote se divide por el pivote
    for i in range(len(t.T)):
        if i != r:
            f = t.T[i][q]
            t.T[i] = [a - f * b for a, b in zip(t.T[i], t.T[r])]   # ceros en el resto de la columna
    t.base[fila - 1] = q
    return t


def no_basicas(t):
    return [j for j in range(len(t.nombres)) if j not in t.base]


def paso_primal(t):
    """Un paso del simplex primal: entra la de costo reducido más negativo y sale la de menor
    razón (si empatan, la de menor índice: su columna está primero). Devuelve "optima", "no acotado" o "continua"."""
    d = t.T[0][:-1]
    q = min(range(len(d)), key=lambda j: (d[j], j))
    if d[q] >= 0:
        print("Ningún costo reducido es negativo: la tabla es óptima.")
        return "optima"
    print("Entra", t.nombres[q], "(costo reducido " + texto(d[q]) + ").")
    filas = [i for i in range(1, len(t.T)) if t.T[i][q] > 0]
    if not filas:
        print("La columna de", t.nombres[q], "no tiene coeficientes positivos: el problema es no acotado.")
        return "no acotado"
    for i in filas:
        print("  razón de la fila de " + t.nombres[t.base[i - 1]] + ": " + texto(t.T[i][-1]) + " / "
              + entre(t.T[i][q]) + " = " + texto(t.T[i][-1] / t.T[i][q]))
    r = min(filas, key=lambda i: (t.T[i][-1] / t.T[i][q], t.base[i - 1]))
    print("Sale", t.nombres[t.base[r - 1]], "(razón mínima).")
    pivotear(t, r, q)
    return "continua"


def paso_dual(t):
    """Un paso del simplex dual: sale la básica con el lado derecho más negativo (si empatan, la de
    menor índice: su columna está primero) y entra, entre
    las columnas con coeficiente negativo en su fila, la de menor valor absoluto del cociente entre
    su costo reducido y ese coeficiente (capítulos 3 y 4). Devuelve "factible", "infactible" o
    "continua"."""
    r = min(range(1, len(t.T)), key=lambda i: (t.T[i][-1], t.base[i - 1]))
    if t.T[r][-1] >= 0:
        print("Ningún lado derecho es negativo: la tabla es factible.")
        return "factible"
    print("Sale", t.nombres[t.base[r - 1]], "(lado derecho " + texto(t.T[r][-1]) + ").")
    cols = [j for j in no_basicas(t) if t.T[r][j] < 0]
    if not cols:
        print("La fila de", t.nombres[t.base[r - 1]], "no tiene coeficientes negativos: el problema es infactible.")
        return "infactible"
    for j in cols:
        print("  cociente de " + t.nombres[j] + ": |" + texto(t.T[0][j]) + " / " + entre(t.T[r][j])
              + "| = " + texto(abs(t.T[0][j] / t.T[r][j])))
    q = min(cols, key=lambda j: (abs(t.T[0][j] / t.T[r][j]), j))
    print("Entra", t.nombres[q], "(menor cociente).")
    pivotear(t, r, q)
    return "continua"


def simplex_primal(t):
    """Simplex primal desde una tabla factible: muestra cada tabla hasta terminar."""
    mostrar(t)
    k = 0
    while True:
        estado = paso_primal(t)
        if estado != "continua":
            return estado
        k += 1
        print("Iteración " + str(k) + ":")
        mostrar(t)


def simplex_dual(t):
    """Simplex dual: muestra cada tabla hasta que ningún lado derecho sea negativo."""
    mostrar(t)
    k = 0
    while True:
        estado = paso_dual(t)
        if estado != "continua":
            return estado
        k += 1
        print("Iteración " + str(k) + ":")
        mostrar(t)


def solucion(t):
    """Valor de cada variable y de z (o de -z) en la tabla."""
    valores = [fractions.Fraction(0)] * len(t.nombres)
    for i, j in enumerate(t.base):
        valores[j] = t.T[i + 1][-1]
    for j, nombre in enumerate(t.nombres):
        print(nombre.ljust(6) + "= " + texto(valores[j]))
    print(t.fila_z.ljust(6) + "= " + texto(t.T[0][-1]))
    return valores
