# Justificaciones de diseño

Documento de apoyo al diseño relacional de la Fase 1 (gasolinera con MySQL). Recoge las decisiones que **no vienen escritas en el enunciado** y las que hubo que razonar, con la frase del enunciado de la que parten, las alternativas que se valoraron y el motivo de la elección.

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

---

## 20. Bloque 3: Clientes y tarjetas de fidelización

### 20.1 Cliente y tarjeta en tablas separadas
- **Enunciado:** "De los clientes registrados se guarda un código único, nombre y datos de contacto. No es obligatorio facilitar todos los medios de contacto." Y "La empresa dispone de tarjetas de fidelización identificadas por un número único. Puede recibir un lote y registrarlo antes de entregarlas: esas tarjetas permanecen sin titular."
- **Decisión:** Dos tablas: `cliente` y `tarjeta_fidelizacion`. `tarjeta_fidelizacion.cliente_id` FK NULLABLE + UNIQUE (1:1 opcional). `fecha_emision` obligatoria en tarjeta, `fecha_asignacion` NULLABLE.
- **Motivo:** Una tarjeta puede existir sin cliente (lote recibido). Un cliente puede no tener tarjeta. No se comparten tarjetas (UNIQUE en cliente_id). Separar permite trazabilidad completa.

### 20.2 Teléfono y email NULLABLE en cliente
- **Enunciado:** "No es obligatorio facilitar todos los medios de contacto; decidid cuáles pueden faltar y documentad el criterio."
- **Decisión:** `telefono` y `email` NULLABLE (no obligatorios).
- **Motivo:** El enunciado lo permite explícitamente. Criterio: al menos uno debería estar presente para contactar, pero BD no lo fuerza (validación en Java).

---

## 21. Bloque 4: Productos (envasados y a granel)

### 21.1 Herencia: Producto abstracto + dos subclases
- **Enunciado:** "Cada producto pertenece a una única modalidad y la mantiene durante toda su comercialización. Una bolsa preparada y una venta a granel del mismo alimento son referencias comerciales diferentes." "Para los productos envasados se indica el formato del envase; para los productos a granel se conserva la precisión de pesada admitida." "Cuando la aplicación prepare una línea de ticket, deberá validar la cantidad y calcular el importe según las reglas de su modalidad. El proceso que prepara el ticket debe poder trabajar con productos de ambas modalidades sin repetir en él todas las decisiones sobre cómo se vende cada uno."
- **Decisión:** `Producto` clase abstracta con `validarCantidad(double)` y `calcularImporte(double)` abstractos. Subclases `ProductoEnvasado` (formato_envase) y `ProductoGranel` (precision_pesada). FK UNIQUE desde cada subclase a `producto.id` (herencia 1:1).
- **Motivo:** Polimorfismo limpio: el ticket trata `List<Producto>` y llama `validarCantidad()` / `calcularImporte()` sin saber la modalidad concreta. Cumple "sin repetir decisiones". Extensible: nueva modalidad = nueva subclase sin tocar código existente.

### 21.2 Validación cantidad envasado: entero positivo
- **Enunciado:** "En los primeros, la cantidad comprada es un número entero positivo de unidades."
- **Decisión:** `validarCantidad()` retorna true solo si `cantidad > 0` y `cantidad == Math.floor(cantidad)` (sin parte decimal).
- **Motivo:** Rechaza 0, negativos, y decimales (1.5 ✗). Acepta 2.0 ✓ (equivalente a entero).

### 21.3 Validación cantidad granel: precisión pesada
- **Enunciado:** "En los segundos, puede ser decimal y debe respetar la precisión de pesada admitida por el producto."
- **Decisión:** `precisionPesada` en `producto_granel` = nº decimales permitidos (3 = 0.001 kg, 2 = 0.01 kg). `validarCantidad()` verifica que `Math.round(cantidad * 10^precision) / 10^precision == cantidad`.
- **Motivo:** Controla que no se introduzcan más decimales de los que la balanza admite. Ej: precisión 3 → 0.500 ✓, 0.123 ✓, 0.1234 ✗.

### 21.4 Precio venta > 0 y snapshot en línea_venta
- **Enunciado:** "Los precios de venta deben estar siempre informados y ser mayores que cero." "Cada línea conserva la cantidad vendida, el precio unitario realmente aplicado y el importe resultante. El precio del catálogo puede cambiar después: esos cambios no deben recalcular ni modificar tickets anteriores."
- **Decisión:** `producto.precio_venta` CHECK > 0. `linea_venta` guarda `precio_unitario` e `importe` como snapshot (no FK a precio actual).
- **Motivo:** Trazabilidad: el ticket refleja lo cobrado realmente, no el precio actual del catálogo.

### 21.5 Productos retirados: estado_comercializacion ENUM
- **Enunciado:** "Los productos retirados deben seguir siendo identificables en las operaciones antiguas."
- **Decisión:** `estado_comercializacion` ENUM('activo','retirado') DEFAULT 'activo'. No se borran, solo cambian estado.
- **Motivo:** Conserva trazabilidad en ventas/devoluciones antiguas. Validación Java: no permitir venta normal de productos 'retirado'.

---

## 22. Bloque 5: Proveedores y suministro

### 22.1 Proveedor: código_interno y NIF únicos
- **Enunciado:** "De los proveedores se guarda un código interno único, identificación fiscal, razón social y datos de contacto."
- **Decisión:** `codigo_interno` UNIQUE, `identificacion_fiscal` UNIQUE. Teléfono/email NULLABLE.
- **Motivo:** NIF único evita duplicados fiscales. Código interno es referencia de negocio.

### 22.2 Suministro: N:M con UNIQUE compuesto
- **Enunciado:** "Un proveedor puede suministrar varios productos y un producto puede comprarse a varios proveedores. Para cada acuerdo interesa conocer la referencia que utiliza ese proveedor, el precio de compra acordado y el plazo habitual de entrega. No se duplicará el mismo acuerdo vigente entre un proveedor y un producto."
- **Decisión:** Tabla `suministro` con `proveedor_id + producto_id` UNIQUE compuesto. Columnas: `referencia_proveedor`, `precio_compra` > 0 CHECK, `plazo_entrega_dias`.
- **Motivo:** UNIQUE compuesto evita duplicado proveedor+producto. Precio compra snapshot por acuerdo.

### 22.3 Regla "al menos uno" y "no eliminar último": fase 2
- **Enunciado:** "Todo proveedor registrado debe suministrar al menos un producto y todo producto del catálogo debe tener al menos un proveedor. Estas condiciones también se aplican a productos retirados... No se puede confirmar un alta incompleta ni eliminar el último acuerdo dejando aislado al proveedor o al producto."
- **Decisión:** BD no lo fuerza (FK RESTRICT no impide 0 acuerdos). Fase 2: transacción conjunta alta proveedor+producto+suministro, y validación antes de borrar último suministro.
- **Motivo:** Requiere lógica multi-tabla/transacciones que Fase 1 no implementa.

---

## 23. Bloque 6: Campañas promocionales

### 23.1 Campaña: fechas con CHECK fin >= inicio
- **Enunciado:** "La empresa prepara campañas con un código único, nombre, descripción y fechas de inicio y fin. La fecha de fin no puede ser anterior a la de inicio."
- **Decisión:** `fecha_inicio`, `fecha_fin` DATE NOT NULL. CHECK `fecha_fin >= fecha_inicio`.
- **Motivo:** Garantía en BD de regla explícita.

### 23.2 Inscripción: UNIQUE cliente+campaña
- **Enunciado:** "Un cliente puede inscribirse en varias campañas y cada campaña puede tener numerosos inscritos. Se conserva la fecha de cada inscripción y no se permite inscribir dos veces al mismo cliente en la misma campaña. La participación requiere que el cliente esté registrado, pero no que tenga tarjeta."
- **Decisión:** `inscripcion_campaña` con `cliente_id + campaña_id` UNIQUE. `fecha_inscripcion` obligatoria. FK a cliente (requiere cliente registrado).
- **Motivo:** Evita duplicados. No exige tarjeta (cliente_id basta).

---

## 24. Bloque 7: Ventas y pagos

### 24.1 Venta: referencia_ticket única global
- **Enunciado:** "Cada venta de tienda se realiza en una única estación y la registra un empleado. Tiene una referencia de ticket única en la empresa... Las compras anónimas también deben poder guardarse."
- **Decisión:** `referencia_ticket` VARCHAR(31) UNIQUE (formato `serie-numero`, ej: `A-0001`). `cliente_id` NULLABLE (compra anónima). `estado_cobro` ENUM('pendiente','parcial','pagado') DEFAULT 'pendiente'.
- **Motivo:** Formato serie+número legible y único global. Estados distinguen cobro multipago en curso.

### 24.2 Línea_venta: snapshot precio + importe
- **Enunciado:** "Cada línea conserva la cantidad vendida, el precio unitario realmente aplicado y el importe resultante. El precio del catálogo puede cambiar después: esos cambios no deben recalcular ni modificar tickets anteriores. Tampoco se reconstruirá un precio antiguo buscando el cambio más cercano en un historial; el precio cobrado debe quedar guardado en la propia línea."
- **Decisión:** `linea_venta` guarda `precio_unitario` e `importe` (cantidad * precio_unitario, redondeado 2 decimales). `numero_orden` UNIQUE por venta.
- **Motivo:** Cumple requisito de no recalcular. Importe guardado evita errores de redondeo acumulado.

### 24.3 Pago_tienda: multipago por venta
- **Enunciado:** "Un cobro de tienda corresponde a una única venta y una venta puede cobrarse mediante uno o varios pagos, por ejemplo parte en efectivo y parte con tarjeta. Se necesita conocer importe, fecha y hora, y medio de pago. Mientras se completa el cobro puede no haber todavía pagos suficientes; al confirmar que la venta está pagada, la suma debe coincidir con su importe."
- **Decisión:** `pago_tienda` con `venta_id` FK, `importe`, `fecha_hora`, `medio_pago` ENUM('efectivo','tarjeta','otro'). Venta.estado_cobro se actualiza en Java: 'pendiente' (0 pagos), 'parcial' (suma < total), 'pagado' (suma == total).
- **Motivo:** Permite multipago. Suma validada en Java/Fase 2 (trigger opcional).

---

## 25. Bloque 8: Devoluciones

### 25.1 Devolución por línea_venta (no por venta)
- **Enunciado:** "Cada devolución registrada corresponde a una línea concreta de una venta ya pagada... Si se devuelven productos de varias líneas, se registran las devoluciones correspondientes a cada una."
- **Decisión:** `devolucion.linea_venta_id` FK (no venta_id). Una devolución = una línea concreta.
- **Motivo:** Trazabilidad granular. Permite devoluciones parciales por línea.

### 25.2 Importe reintegrado desde precio original
- **Enunciado:** "El importe se calcula a partir del precio que se cobró en la venta original, no del precio vigente."
- **Decisión:** `importe_reintegrado` calculado en Java usando `linea_venta.precio_unitario` (snapshot), no `producto.precio_venta`.
- **Motivo:** Garantiza que devolución usa precio real cobrado.

### 25.3 Acumulación no supera original: fase 2
- **Enunciado:** "Se permiten devoluciones parciales y varias devoluciones sucesivas de una misma línea, siempre que la cantidad total aceptada no supere la comprada... El criterio de redondeo debe evitar que varias devoluciones parciales permitan reintegrar más del importe de la línea."
- **Decisión:** BD no controla acumulación (requiere SUM sobre devoluciones previas). Fase 2: trigger BEFORE INSERT o validación Java que sume `devolucion.cantidad` previas y compare con `linea_venta.cantidad`. Redondeo 2 decimales en cada importe.
- **Motivo:** Control multi-fila no viable en CHECK simple.

### 25.4 apta_reventa BOOLEAN
- **Enunciado:** "También se indica si la mercancía devuelta es apta para volver a venderse. Registrar una devolución a granel no implica que el alimento pueda volver al dispensador."
- **Decisión:** `apta_reventa` BOOLEAN DEFAULT FALSE.
- **Motivo:** Diferencia entre envasado (puede volver a estantería) y granel (no vuelve al dispensador).

---

## 26. Bloque 9: Incidencias

### 26.1 Incidencia: responsable nullable, solo actual
- **Enunciado:** "En cada estación se registran incidencias con una referencia única, descripción, fecha y hora de apertura y estado. Al abrir una incidencia puede no conocerse todavía quién la atenderá." "Una incidencia puede permanecer sin asignar o tener un único empleado responsable en cada momento... En esta fase solo es necesario conservar al responsable actual."
- **Decisión:** `empleado_responsable_id` FK NULLABLE. `estado` ENUM('abierta','en_proceso','cerrada') DEFAULT 'abierta'. `referencia_unica` UNIQUE global.
- **Motivo:** Fase 1 solo responsable actual (no historial). Separado de supervisión y funciones.

---

## 27. Bloque 10: Historial de precios

### 27.1 Trigger obligatorio AFTER UPDATE
- **Enunciado:** "Cada vez que se modifique realmente el precio de venta de un producto, MySQL deberá registrar automáticamente el producto afectado, el precio anterior, el nuevo y la fecha y hora del cambio. Este comportamiento se implementará mediante un trigger de la base de datos y funcionará también si el precio se modifica directamente desde una herramienta SQL. El programa Java no será el encargado de insertar ese registro."
- **Decisión:** Trigger `trg_producto_historial_precio` AFTER UPDATE ON `producto`. Inserta en `historial_precio` SOLO si `NEW.precio_venta <> OLD.precio_venta`. No registra INSERT (creación), ni UPDATE mismo precio, ni UPDATE otros campos.
- **Motivo:** Cumple requisito exacto: automático en BD, solo cambios reales de precio.

### 27.2 Transacciones revierten historial
- **Enunciado:** "Con las tablas InnoDB exigidas en esta práctica, si se modifica un precio dentro de una transacción y después se deshace, también debe desaparecer la entrada histórica producida por ese cambio."
- **Decisión:** Trigger AFTER + InnoDB → ROLLBACK revierte tanto precio como fila en `historial_precio` (misma transacción).
- **Motivo:** Comportamiento nativo de InnoDB + trigger AFTER. No se necesita trigger compensatorio.

---

## 28. Decisiones transversales

### 28.1 PK siempre INT UNSIGNED AUTO_INCREMENT
- **Enunciado:** "Todas las tablas [...] tendrán una clave primaria formada por un único entero autoincremental."
- **Decisión:** Aplicado a TODAS las 26 tablas (incluidas asociaciones, históricos, periodos).
- **Motivo:** Regla explícita. Identidad técnica separada de referencias de negocio.

### 28.2 FK siempre RESTRICT
- **Enunciado:** "Indicad las referencias entre tablas y qué debe suceder cuando se intenta modificar o eliminar información relacionada." + "se conserva el rastro de lo ocurrido" (múltiples menciones).
- **Decisión:** `ON DELETE RESTRICT` y `ON UPDATE RESTRICT` en TODAS las FK.
- **Motivo:** Impide borrado/cambio accidental de datos referenciados. Conserva rastro completo.

### 28.3 Textos VARCHAR, teléfonos VARCHAR, fechas DATE/DATETIME
- **Decisión:** `VARCHAR` para todos los textos (incluye teléfono). `DATE` para fechas, `DATETIME` para timestamps. `DECIMAL` para dinero/cantidades.
- **Motivo:** Teléfono como texto conserva prefijos/espacios. `DECIMAL` evita errores flotantes en dinero.

---

## 29. Debates resueltos (§6 context.md)

### 29.1 §6.1: UNIQUE parcial en `asignacion_funcion` → **Opción B (NO añadir)**
- **Regla:** "No se admiten periodos solapados de una misma función para una misma persona."
- **Decisión:** No añadir `UNIQUE (empleado_id, tipo_funcion_id, fecha_inicio)`.
- **Justificación:** UNIQUE solo evita mismo `fecha_inicio` duplicado. **No detecta solapes reales** (rangos que se cruzan con inicios distintos). Ej: periodo 1/1–31/3 y 15/1–15/2 tienen inicio distinto → UNIQUE lo permite, pero hay solape. Validación completa requiere comparar `fecha_inicio` y `fecha_fin` entre filas → trigger o Java Fase 2. Añadir UNIQUE daría falsa sensación de seguridad.

### 29.2 §6.2: `nivel_autorizacion` en `funcion_jefe_estacion` → **Opción B (VARCHAR)**
- **Decisión:** `VARCHAR(20)` con valores `'basico'`, `'avanzado'`, `'total'` + CHECK.
- **Justificación:** Legible en consultas directas. Extensible sin migración (añadir `'super'` no toca esquema). Orden requiere `CASE` en SQL pero en Java es trivial (`enum` con `ordinal()`). Incluye CHECK para integridad en BD.

### 29.3 §6.3: CHECK `supervisor_id <> id` → **Opción A (SÍ en BD)**
- **Decisión:** `CONSTRAINT chk_empleado_no_auto_supervision CHECK (supervisor_id <> id)`.
- **Justificación:** Costo cero, evita error tonto directo (auto-supervisión). Ciclos indirectos (A→B→C→A) igual requieren validación en Java (recorrido grafo), así que el CHECK no los resuelve pero tampoco estorba. MySQL 8.0.16+ soporta CHECK.

### 29.4 §6.4: `texto_pie` nullable → **Opción A (NULL)**
- **Decisión:** `texto_pie` VARCHAR(255) NULL.
- **Justificación:** Semántica: "no hay texto" ≠ "texto vacío". El enunciado dice "el texto que aparece al pie" — puede faltar.

### 29.5 §6.5: Referencia ticket formato → **Opción A (serie-número)**
- **Decisión:** `referencia_ticket` VARCHAR(31) = `serie (≤20) + '-' + número (≤10)`.
- **Justificación:** Cumple "serie por estación + contador + única empresa". Legible, ordenable, longitud controlada.

### 29.6 §6.6: Modelo Java Producto → **Opción A (Herencia abstracta + polimorfismo)**
- **Decisión:** `Producto` abstracto → `ProductoEnvasado` / `ProductoGranel` con `validarCantidad()` y `calcularImporte()` sobrescritos.
- **Justificación:** Limpio OO. El ticket trata `List<Producto>` y llama métodos polimórficos sin `if/else` por modalidad. Cumple "sin repetir decisiones". Extensible: nueva modalidad = nueva subclase.

### 29.7 §6.7: Migración paquete Java → **Opción B (Mantener default package)**
- **Decisión:** NO refactorizar a paquete en Fase 1.
- **Justificación:** Código CSV/JSON heredado funciona en default package. Refactor ahora rompería o requeriría cambios en clases heredadas que no se deben tocar ("conservar funcionalidades anteriores"). Fase 2 hará paquete al integrar JDBC.

---

## 30. Reglas pendientes consolidadas (Fase 2)

| Regla | Tablas afectadas | Tratamiento Fase 2 |
|-------|------------------|-------------------|
| Estación sin ficha | `estacion`, `configuracion_facturacion` | Transacción conjunta INSERT ambas |
| Estación sin surtidores / no retirar último | `estacion`, `surtidor` | Trigger BEFORE DELETE surtidor + validación alta |
| Periodos solapados misma función | `asignacion_funcion` | Trigger BEFORE INSERT/UPDATE comparando rangos |
| Coherencia `tipo_funcion_id` vs tabla específica | `asignacion_funcion` + 4 específicas | Trigger AFTER INSERT/UPDATE verificando coincidencia |
| Ciclos supervisión indirectos | `empleado.supervisor_id` | Validación Java: recorrido grafo detectando visitados |
| Devolución acumulada > original | `devolucion`, `linea_venta` | Trigger BEFORE INSERT sumando previas + redondeo seguro |
| Proveedor/Producto sin acuerdos | `proveedor`, `producto`, `suministro` | Transacción conjunta alta + validación antes de borrar último |
| Suma pagos = total venta | `venta`, `pago_tienda` | Trigger AFTER INSERT/UPDATE/DELETE en pago_tienda actualizando estado_cobro |
| Último surtidor no borrable | `surtidor` | Trigger BEFORE DELETE contando surtidores por estación |
