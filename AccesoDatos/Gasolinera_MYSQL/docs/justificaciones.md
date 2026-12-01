# Justificaciones de diseño

Documento de apoyo al diseño relacional de la Fase 1 (gasolinera con MySQL). Recoge las decisiones que **no vienen escritas en el enunciado** y las que hubo que razonar, con la frase del enunciado de la que parten, las alternativas que se valoraron y el motivo de la elección.

Estado: bloque 1 cerrado (estaciones, ficha de facturación, combustibles y surtidores) y bloque 2 en curso (empleados, tipos de función y periodos de función). Se irá ampliando con el resto de bloques. Las decisiones se han tomado a partir del debate con la IA, que propuso opciones y pegas; la elección final en cada caso es mía.

---

## 1. Cada tabla tiene un `id` autoincremental además de su código de negocio

- **Enunciado:** "Todas las tablas [...] tendrán una clave primaria formada por un único entero autoincremental" y "Diferenciad la identidad técnica de cada registro de sus referencias de negocio".
- **Decisión:** `id` automático como clave primaria en todas las tablas, y los códigos de negocio (`codigo`, `codigo_configuracion`, `codigo_equipo`) como columnas UNIQUE.
- **Motivo:** el `id` sirve para que las tablas se unan entre sí; el código es el dato que usan las personas. En la ficha, además, el enunciado dice que soporte identifica la ficha por su código, así que no se puede prescindir de él.

## 2. Todas las columnas de `estacion` son obligatorias

- **Enunciado:** "De cada una necesita conocer su código interno [...], su nombre comercial, dirección, teléfono y fecha de apertura."
- **Alternativas:** dejar alguna columna (por ejemplo el teléfono) como opcional.
- **Decisión:** todas obligatorias.
- **Motivo:** el texto dice que la empresa "necesita conocer" todos esos datos y en ningún sitio indica que alguno pueda faltar.

## 3. La ficha de facturación es una tabla separada de la estación

- **Enunciado:** "Cada estación dispone de una ficha propia de configuración de facturación, con un código de configuración único [...]". Además, el servicio de soporte identifica la ficha por ese código, y el texto dice que no debe confundirse con los datos fiscales de la empresa.
- **Alternativas:** juntar estación y ficha en una sola tabla.
- **Decisión:** dos tablas.
- **Motivo:** el enunciado trata la ficha como algo con identidad propia (su propio código único). La desventaja es que el alta de una estación requiere dos pasos, y eso se controla con una transacción (ver "Reglas pendientes").

## 4. En la ficha, tres columnas obligatorias y `texto_pie` opcional

- **Enunciado:** la ficha tiene "un código de configuración único, la serie de sus tickets, el siguiente número que debe utilizar y el texto que aparece al pie de los justificantes". No indica cuáles son obligatorias.
- **Decisión:** `codigo_configuracion`, `serie_tickets` y `siguiente_numero` obligatorias; `texto_pie` opcional.
- **Motivo:** las tres primeras son necesarias para poder numerar un ticket. El texto del pie no es necesario para emitirlo. **Esta decisión no sale del enunciado**, es una suposición razonada.

## 5. La unión estación-ficha va en la ficha (`estacion_id`), obligatoria y UNIQUE

- **Enunciado:** "Una estación debe tener exactamente una ficha y una ficha solo puede corresponder a una estación" y "no admite estaciones sin su ficha ni fichas independientes". El texto exige que ambas estén relacionadas, pero no dice cómo.
- **Alternativas:** poner la columna en `estacion`, apuntando a la ficha.
- **Decisión:** columna `estacion_id` en `configuracion_facturacion`, clave foránea hacia `estacion.id`, obligatoria y UNIQUE.
- **Motivo:** la estación es la tabla principal y la ficha depende de ella, así que la ficha es la que guarda la referencia. Obligatoria porque no pueden existir fichas independientes; UNIQUE porque una estación solo puede tener una ficha. Con la otra opción, para crear una estación habría que tener antes su ficha, y la ficha todavía no sabría de quién es.
- **Límite:** la base de datos no puede impedir que una estación quede sin ficha. Ver "Reglas pendientes".

## 6. En `surtidor`, la columna `estacion_id` va en el surtidor, es obligatoria y no es UNIQUE

- **Enunciado:** "Un surtidor pertenece siempre a una única estación y no se registran equipos que todavía no tengan destino. Una estación puede tener varios."
- **Decisión:** `estacion_id` en `surtidor`, obligatoria, sin UNIQUE.
- **Motivo:** obligatoria porque no se registran equipos sin destino. Va en el surtidor porque una columna solo puede guardar un valor: si estuviera en `estacion`, cada estación solo podría apuntar a un surtidor. Sin UNIQUE porque varios surtidores comparten estación (a diferencia de la ficha, que es de uno a uno).

## 7. Restricción UNIQUE compuesta (`estacion_id`, `numero_visible`)

- **Enunciado:** "Dos surtidores de una misma estación no pueden tener el mismo número visible; ese número sí puede repetirse en estaciones distintas."
- **Alternativas descartadas:** UNIQUE solo en `numero_visible` (impediría que dos estaciones tengan su surtidor 1) o solo en `estacion_id` (impediría tener varios surtidores por estación).
- **Decisión:** UNIQUE sobre la pareja de columnas.
- **Motivo:** cada estación tiene su propia numeración sin repetirse y varias estaciones pueden usar los mismos números.

## 8. El tipo de combustible se guarda en una tabla aparte (`tipo_combustible`)

- **Enunciado:** "el tipo de combustible dispensado". No dice qué valores existen ni si la lista puede crecer.
- **Alternativas:** (a) texto libre, descartada por el riesgo de escribir el mismo combustible de varias formas; (b) lista cerrada en la propia columna (ENUM), que obliga a cambiar el esquema para añadir combustibles; (c) tabla aparte.
- **Decisión:** tabla aparte, con `id` y `nombre` (UNIQUE), y `surtidor.tipo_combustible_id` como clave foránea obligatoria y sin UNIQUE.
- **Motivo:** si la empresa añade combustibles nuevos (gas, eléctrico...), basta con añadir una fila, sin modificar la estructura. **Esta tabla no sale del enunciado.** El coste es una tabla y una unión más. `tipo_combustible_id` no es UNIQUE porque varios surtidores pueden dispensar el mismo combustible.

## 9. `estado_servicio`: lista cerrada con tres valores y valor por defecto "no disponible"

- **Enunciado:** "su estado de servicio" y "Que un surtidor esté temporalmente averiado no significa que deje de pertenecer a ella". Solo se menciona el estado "averiado".
- **Alternativas:** dos valores (disponible, averiado); o una tabla aparte como con el combustible.
- **Decisión:** ENUM con `disponible`, `no disponible` y `averiado`; obligatoria; por defecto `no disponible`.
- **Motivo:** son pocos valores y casi no cambian, por eso una lista cerrada es suficiente. "No disponible" cubre el caso de un surtidor que no está roto pero todavía no se ha habilitado (por ejemplo, recién dado de alta). Como valor por defecto es la opción segura: un surtidor nuevo no figura como utilizable hasta que alguien lo habilita. **Solo "averiado" sale del enunciado.**
- **Fuera de alcance:** el enunciado dice que "la gestión detallada de depósitos, mangueras, suministros de combustible y repostajes queda fuera del encargo", así que "sin combustible" no se modela como estado.

## 10. Orden de creación de las tablas

- **Motivo:** una tabla solo puede apuntar a otra que ya existe. Por eso en `01_esquema.sql` van primero `estacion` y `tipo_combustible`, y después `configuracion_facturacion` y `surtidor`.

## 11. Tipos de columna

- **Enunciado:** pide explicar "columnas, tipos, claves, campos obligatorios u opcionales, valores predeterminados y restricciones". No fija ningún tipo ni longitud en el bloque 1.
- **Decisión:** textos como `VARCHAR` con estas longitudes: `codigo` 20, `nombre_comercial` 100, `direccion` 200, `telefono` 20, `tipo_combustible.nombre` 50, `codigo_configuracion` 20, `serie_tickets` 20, `texto_pie` 255, `codigo_equipo` 20. Fechas como `DATE`. `siguiente_numero` como `INT UNSIGNED` y `numero_visible` como `SMALLINT UNSIGNED`.
- **Motivo:** las longitudes son medidas razonables mías; lo que da problemas es quedarse corto, y un `VARCHAR` más largo no ocupa más espacio. `serie_tickets` se subió de 10 a 20 para que una serie larga no se corte. Los números van sin signo porque no existe un ticket -5 ni un surtidor -2.

## 12. El teléfono se guarda como texto

- **Decisión:** `telefono` como `VARCHAR`, no como número.
- **Motivo:** un número perdería el `+` y los espacios del prefijo, y un `INT` no llega a guardar un teléfono con prefijo (por ejemplo 34600123456). Además es un dato con el que no se hacen operaciones. En la tabla se ve más limpio y el prefijo se reconoce como prefijo.

## 13. Borrados y cambios de id: RESTRICT

- **Enunciado:** "Indicad las referencias entre tablas y qué debe suceder cuando se intenta modificar o eliminar información relacionada." No dice qué hacer con las estaciones. Sí insiste en conservar el rastro: "Los productos retirados deben seguir siendo identificables en las operaciones antiguas", "Los cambios de adscripción no alteran la estación que consta en sus ventas anteriores" y "Venta y devoluciones permiten reconstruir lo sucedido".
- **Alternativas:** `CASCADE` (borrar en cadena) y `SET NULL` (dejar datos sin madre).
- **Decisión:** `ON DELETE RESTRICT` y `ON UPDATE RESTRICT` en las tres claves foráneas del bloque 1 (ficha → estación, surtidor → estación, surtidor → tipo de combustible).
- **Motivo:** `SET NULL` queda descartada porque las columnas son obligatorias y el enunciado no admite surtidores sin destino ni fichas sueltas. `CASCADE` es peligrosa: al borrar una estación arrastraría todo lo que depende de ella, y más adelante eso incluirá sus ventas. Con `RESTRICT`, MySQL obliga a hacerlo con intención. **Esta decisión es una deducción por analogía:** las frases del enunciado hablan de productos, ventas y personal, no de estaciones.
- **Efecto:** se puede mover un surtidor a otra estación (cambiar su `estacion_id`), pero no cambiar el `id` de una estación.

## 14. `siguiente_numero` empieza en 1

- **Enunciado:** habla del "siguiente número que debe utilizar", sin indicar con cuál empieza.
- **Decisión:** valor predeterminado 1.
- **Motivo:** es lo que se espera de un ticket: el primero es el número 1. Con 0 funcionaría igual, pero un "ticket 0" parece un ticket que no existe.

## 15. Nombre de la base de datos

- **Decisión:** `gasolinera`.
- **Motivo:** el enunciado no fija nombre. Se elige uno sencillo para no confundirse. Debe coincidir en los scripts y en la conexión JDBC.

## 16. Tabla `empleado`: unicidad y obligatoriedad

- **Enunciado:** "Cada empleado tiene un número interno único, documento de identidad, nombre, datos de contacto y fecha de incorporación. En esta versión trabaja adscrito a una única estación, que puede tener varios empleados." No dice si el documento es único ni qué son los datos de contacto.
- **Decisiones:** `numero_interno` UNIQUE (lo dice el texto). `documento_identidad` UNIQUE: una persona no puede figurar dos veces en la empresa (**deducción mía**). Contacto en dos columnas, `telefono` y `email`, ambas obligatorias para poder localizar siempre al empleado. `email` UNIQUE, porque cada persona tiene su correo de empresa (rectifiqué mi primera idea de dejarlo sin UNIQUE). `telefono` sin UNIQUE: puede ser un fijo compartido de la estación o de una familia.
- **Pega asumida:** un buzón de grupo compartido no cabe como email de un empleado.
- **`estacion_id`:** obligatoria, porque "trabaja adscrito a una única estación"; sin UNIQUE porque una estación puede tener varios. El enunciado **no** obliga a que una estación tenga empleados (a diferencia de los surtidores). Uniones con `RESTRICT`.
- **Tipos:** `documento_identidad` y `numero_interno` como `VARCHAR(20)` (el documento lleva letra; DNI, NIE y pasaporte caben, con unos 9 caracteres; el número interno puede tener ceros delante o prefijo, como "EMP-0042", que un entero perdería). `nombre` y `email` `VARCHAR(100)`, `telefono` `VARCHAR(20)`, `fecha_incorporacion` `DATE`.

## 17. Las funciones van en una tabla de periodos, no en una columna del empleado

- **Enunciado:** "en estaciones pequeñas puede trabajar como cajero y expendedor a la vez", "Estas funciones se asignan y retiran de manera independiente", "Una persona puede abandonar una función y recuperarla después con otras condiciones", "El historial anterior debe permanecer intacto".
- **Alternativa descartada:** una columna `tipo_empleado` en `empleado`: solo guarda un valor, no admite varias funciones a la vez ni conserva el historial.
- **Decisión:** tabla `asignacion_funcion`, con una fila por periodo de una función (`empleado_id`, `tipo_funcion_id`, `fecha_inicio`, `fecha_fin`). No se borran filas: así queda el historial, y recuperar una función es un periodo nuevo.
- **`fecha_fin` opcional:** el enunciado habla de "la fecha de fin cuando termine". Vacía significa que sigue en la función; obligatoria obligaría a inventar una fecha falsa. `fecha_inicio` sí es obligatoria.
- **Sin UNIQUE en `empleado_id`:** una persona tiene varios periodos.
- **Empleados sin funciones:** no necesitan nada especial, basta con que no tengan filas.

## 18. Condiciones específicas: tabla común y una tabla por función

- **Enunciado:** cada función lleva un dato propio (límite de devoluciones del cajero, acreditación con número y caducidad del expendedor, presupuesto del responsable de tienda, nivel de autorización del jefe) y "La empresa prevé añadir otras funciones en el futuro, con información específica propia."
- **Alternativa descartada:** una sola tabla con una columna para cada dato propio: cada fila dejaría casi todas vacías y habría que modificarla con cada función nueva.
- **Decisión (idea propia):** `asignacion_funcion` guarda lo común, y una tabla específica por función guarda solo su dato propio y apunta a la asignación.
- **Un conjunto de condiciones por periodo:** la clave foránea de cada tabla específica irá con UNIQUE. Si cambian las condiciones (por ejemplo, el límite sube de 50 a 80 €), se cierra el periodo y se abre uno nuevo. Así el historial queda en las fechas del propio periodo. La alternativa (varios límites dentro de un periodo) obligaría a un historial dentro del historial que el enunciado no pide.
- **Estado:** las tablas específicas están **pendientes de diseñar** (columnas, tipos y obligatoriedad).

## 19. El tipo de función, en una columna y en una tabla aparte

- **Decisión:** `asignacion_funcion` lleva `tipo_funcion_id`, que apunta a la tabla `tipo_funcion` (`id`, `nombre` UNIQUE). Se guarda el tipo en la tabla común aunque la tabla específica ya lo indique implícitamente.
- **Motivo:** se ve de un vistazo el puesto de cada periodo sin consultar otras tablas. El enunciado permite duplicar con una razón ("Evitad duplicar información salvo que exista una razón").
- **Tabla aparte, no lista cerrada:** el enunciado prevé funciones nuevas, y con una tabla se añaden filas sin modificar la columna. Matiz: una función nueva seguirá necesitando su tabla específica. **`tipo_funcion` no sale del enunciado.**
- **Riesgo asumido:** la base de datos no impide que `tipo_funcion_id` no coincida con la tabla específica en la que aparece el periodo. Pendiente para la fase 2.

---

## Reglas pendientes (que la base de datos no garantiza sola)

| Regla del enunciado | Estado | Cómo se tratará |
|---|---|---|
| "No admite estaciones sin su ficha" | Pendiente (fase 2) | Alta de estación y ficha dentro de una misma transacción: o se guardan las dos o ninguna. No se usan referencias circulares imposibles de cargar. |
| "Cada estación tiene al menos un surtidor" y "No se permite retirar su último surtidor" | Pendiente (fase 2) | Control adicional al dar de alta una estación y al borrar un surtidor (trigger o lógica de la aplicación), por decidir. |

## Reglas pendientes del bloque 2

| Regla del enunciado | Estado | Cómo se tratará |
|---|---|---|
| "No se admiten periodos solapados de una misma función para una misma persona" | Pendiente (fase 2) | Un `UNIQUE` no compara rangos de fechas. Trigger o control en la aplicación. Posible protección parcial, **por decidir**: `UNIQUE (empleado_id, tipo_funcion_id, fecha_inicio)`, que solo evita periodos duplicados, no solapes en general. |
| Coherencia entre `tipo_funcion_id` y la tabla específica del periodo | Pendiente (fase 2) | Control adicional. |
| Supervisión: nadie se supervisa a sí mismo ni depende de alguien bajo su supervisión | **Sin diseñar todavía** | Parte 3 del bloque 2. |

## Para más adelante

- Longitud de la referencia de ticket completa (serie + guion + número) cuando se diseñe la tabla de ventas: la referencia debe ser única en toda la empresa.
