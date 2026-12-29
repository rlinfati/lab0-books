# simplex.jl — tablas simplex para los notebooks del lado J de «Del modelo a la solución»
# (Colección de Libros de Investigación Operativa). © 2027 Rodrigo Linfati · Licencia CC BY-NC-SA 4.0.
#
# Es la única excepción a la regla «código lineal, sin funciones» del lado J: los notebooks de
# modelos se escriben con JuMP, y estas funciones solo muestran e iteran las tablas simplex del
# libro, con aritmética exacta (fracciones). Los notebooks lo cargan con include("../simplex.jl")
# o, en Colab, lo descargan antes.
#
# Convención del libro (capítulo 2): la tabla MAXIMIZA. La primera fila es la de z (o la de -z, si
# el modelo es un mínimo resuelto como el máximo de -z) y trae los costos reducidos: un número
# negativo indica una variable que puede mejorar z. La última columna es el lado derecho.

"""
Una tabla simplex: `T` tiene una fila por restricción más la fila z (la primera) y una columna
por variable más el lado derecho (la última); `base[i]` es la variable básica de la fila i + 1.
"""
mutable struct Tabla
    T::Matrix{Rational{Int}}
    base::Vector{Int}
    nombres::Vector{String}
    fila_z::String
end

"""
    tabla_inicial(c, A, b; variables, holguras, fila_z = "z")

Tabla inicial de `max c'x` con `A x <= b` y `x >= 0`, con una holgura por restricción como base.
`b` puede tener negativos (para el simplex dual). Un mínimo se escribe como el máximo de `-c`, con
`fila_z = "-z"`. Una restricción `>=` se escribe multiplicada por -1 (capítulo 1).
"""
function tabla_inicial(c, A, b; variables, holguras = ["h$i" for i in 1:length(b)], fila_z = "z")
    m, n = size(A)
    T = zeros(Rational{Int}, m + 1, n + m + 1)
    T[1, 1:n] = -Rational{Int}.(c)
    for i in 1:m
        T[i+1, 1:n] = Rational{Int}.(A[i, :])
        T[i+1, n+i] = 1
        T[i+1, end] = b[i]
    end
    return Tabla(T, collect(n+1:n+m), vcat(String.(variables), String.(holguras)), fila_z)
end

texto(v::Rational) = denominator(v) == 1 ? string(numerator(v)) : string(numerator(v), "/", denominator(v))
# dentro de un cociente, una fracción va entre paréntesis: 20 / (1/2)
entre(v::Rational) = denominator(v) == 1 ? texto(v) : string("(", texto(v), ")")

"""Muestra la tabla, con fracciones exactas."""
function mostrar(t::Tabla)
    ancho = max(8, maximum(length(texto(v)) for v in t.T) + 2, maximum(length.(t.nombres)) + 2)
    println(rpad("Base", 6), join(lpad.(t.nombres, ancho)), lpad("Lado derecho", 14))
    filas = vcat([t.fila_z], t.nombres[t.base])
    for i in 1:size(t.T, 1)
        println(rpad(filas[i], 6), join(lpad.(texto.(t.T[i, 1:end-1]), ancho)), lpad(texto(t.T[i, end]), 14))
        i == 1 && println("-"^(6 + ancho * length(t.nombres) + 14))
    end
    println()
end

columna(t::Tabla, v) = v isa Integer ? v : findfirst(==(String(v)), t.nombres)

"""
    pivotear!(t, fila, entra)

Pivotea: `fila` es la fila de restricción (1 = la primera bajo la fila z) cuya básica sale, y
`entra` la variable que entra (su nombre o su número de columna).
"""
function pivotear!(t::Tabla, fila::Integer, entra)
    q = columna(t, entra)
    r = fila + 1
    t.T[r, :] = t.T[r, :] / t.T[r, q]                   # la fila pivote se divide por el pivote
    for i in 1:size(t.T, 1)
        if i != r
            t.T[i, :] = t.T[i, :] - t.T[i, q] * t.T[r, :]   # ceros en el resto de la columna
        end
    end
    t.base[fila] = q
    return t
end

no_basicas(t::Tabla) = [j for j in 1:length(t.nombres) if !(j in t.base)]

"""
Un paso del simplex primal: entra la de costo reducido más negativo y sale la de menor razón (si
empatan, la de menor índice: su columna está primero).
Devuelve :optima, :no_acotado o :continua.
"""
function paso_primal!(t::Tabla)
    d = t.T[1, 1:end-1]
    q = argmin(d)
    if d[q] >= 0
        println("Ningún costo reducido es negativo: la tabla es óptima.")
        return :optima
    end
    println("Entra ", t.nombres[q], " (costo reducido ", texto(d[q]), ").")
    filas = [i for i in 1:length(t.base) if t.T[i+1, q] > 0]
    if isempty(filas)
        println("La columna de ", t.nombres[q], " no tiene coeficientes positivos: el problema es no acotado.")
        return :no_acotado
    end
    for i in filas
        println("  razón de la fila de ", t.nombres[t.base[i]], ": ", texto(t.T[i+1, end]), " / ",
                entre(t.T[i+1, q]), " = ", texto(t.T[i+1, end] / t.T[i+1, q]))
    end
    r = filas[argmin([(t.T[i+1, end] / t.T[i+1, q], t.base[i]) for i in filas])]
    println("Sale ", t.nombres[t.base[r]], " (razón mínima).")
    pivotear!(t, r, q)
    return :continua
end

"""
Un paso del simplex dual: sale la básica con el lado derecho más negativo (si empatan, la de
menor índice: su columna está primero) y entra, entre las
columnas con coeficiente negativo en su fila, la de menor valor absoluto del cociente entre su
costo reducido y ese coeficiente (capítulos 3 y 4). Devuelve :factible, :infactible o :continua.
"""
function paso_dual!(t::Tabla)
    b = t.T[2:end, end]
    r = argmin([(b[i], t.base[i]) for i in 1:length(b)])
    if b[r] >= 0
        println("Ningún lado derecho es negativo: la tabla es factible.")
        return :factible
    end
    println("Sale ", t.nombres[t.base[r]], " (lado derecho ", texto(b[r]), ").")
    cols = [j for j in no_basicas(t) if t.T[r+1, j] < 0]
    if isempty(cols)
        println("La fila de ", t.nombres[t.base[r]], " no tiene coeficientes negativos: el problema es infactible.")
        return :infactible
    end
    for j in cols
        println("  cociente de ", t.nombres[j], ": |", texto(t.T[1, j]), " / ", entre(t.T[r+1, j]),
                "| = ", texto(abs(t.T[1, j] / t.T[r+1, j])))
    end
    q = cols[argmin([abs(t.T[1, j] / t.T[r+1, j]) for j in cols])]
    println("Entra ", t.nombres[q], " (menor cociente).")
    pivotear!(t, r, q)
    return :continua
end

"""Simplex primal desde una tabla factible: muestra cada tabla hasta terminar."""
function simplex_primal!(t::Tabla)
    mostrar(t)
    k = 0
    while true
        estado = paso_primal!(t)
        estado == :continua || return estado
        k += 1
        println("Iteración ", k, ":")
        mostrar(t)
    end
end

"""Simplex dual: muestra cada tabla hasta que ningún lado derecho sea negativo."""
function simplex_dual!(t::Tabla)
    mostrar(t)
    k = 0
    while true
        estado = paso_dual!(t)
        estado == :continua || return estado
        k += 1
        println("Iteración ", k, ":")
        mostrar(t)
    end
end

"""Valor de cada variable y de z (o de -z) en la tabla."""
function solucion(t::Tabla)
    valores = zeros(Rational{Int}, length(t.nombres))
    for (i, j) in enumerate(t.base)
        valores[j] = t.T[i+1, end]
    end
    for j in 1:length(t.nombres)
        println(rpad(t.nombres[j], 6), "= ", texto(valores[j]))
    end
    println(rpad(t.fila_z, 6), "= ", texto(t.T[1, end]))
    return valores
end
