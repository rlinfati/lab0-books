# Empresas Collao — ficha de la empresa ficticia de la colección

> Fuente de verdad para que todos los ejemplos sean coherentes entre capítulos y libros.
> Si un capítulo inventa un dato nuevo y permanente (una planta, un producto), se agrega aquí.

**Empresas Collao** es un holding familiar **ficticio**, con casa matriz en Concepción. Los montos
se expresan en pesos (M\$, MM\$), con magnitudes que se entienden en Chile. Partió como una mueblería y hoy tiene varias divisiones. Cada ejemplo ocurre
en una división; así el libro recorre industrias distintas con un mismo "personaje".

| División | Dónde | Qué hace | Capítulos típicos |
|---|---|---|---|
| **Collao Maderas** | Concepción | Muebles de pino: escritorios, estantes, veladores, camarotes | Anatomía, capacidad, método gráfico |
| **Collao Alimentos** | Chillán | Empanadas, pan amasado, yogur, néctares; pico en Fiestas Patrias | Demanda, varios períodos, caso integrador (lado B) |
| **Collao Minería** | Antofagasta | Planta que mezcla concentrados de cobre para exportar | Mezclas |
| **Collao Acuícola** | Puerto Montt | Planta de alimento para salmones | Mezclas, procesos |
| **Collao Energía** | Desierto de Atacama | Planta solar con batería; vende energía al sistema eléctrico | Varios períodos |
| **Collao Buses** | Santiago | Terminal de buses eléctricos de transporte público | Caso integrador (lado B, cap. 7) |
| **Collao Servicios** | Concepción | Cafeterías, centro de llamados, casino | Turnos y cobertura |
| **Collao Agro** | Ñuble | Campos agrícolas: trigo, maíz, arándanos | Proporciones, unidades |
| **Collao Bebidas** | Chillán y Los Ángeles | Envasado de jugos, néctares, bebidas y aguas | Índices, varios períodos |
| **Collao Textil** | Chillán | Confección de poleras, polerones y chaquetas | Índices |
| **Collao Café** | Concepción | Tostaduría y envasado de café en grano | Índices, mezclas |
| **Collao Retail** | Santiago y Concepción (centros de distribución) | Tiendas | Índices, turnos |
| **Collao Finanzas** | Concepción | Tesorería del holding: caja, inversiones, créditos | Flujo de caja |

Otras empresas ficticias (autorizadas por el autor, usar si hace falta variedad, p. ej. un
cliente, un proveedor o un competidor de Collao):

- **Empresas Los Lirios**.
- **Empresas Nonguén**

Reglas:
- Montos en M$ (miles de pesos) o MM$ (millones), plausibles en Chile.
- Los datos de un ejemplo **no** tienen que coincidir con los de otro capítulo, salvo que el
  texto diga explícitamente que se retoma un ejemplo anterior.

## Registro de ejemplos

El registro de ejemplos y ejercicios son las propias fuentes: los ids `exm-…` (lado A) y `exr-…`
(lado B) de `linear-modeling/chapters/*.qmd`, con su línea «Código en el lado J». Para listarlos:
`grep -n "{#exm-\|{#exr-" linear-modeling/chapters/*.qmd`. Al crear un ejemplo nuevo, revíselos
para no repetir contextos ni datos.
