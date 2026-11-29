# Contexto: gasolinera con MySQL (Fase 1)

Última actualización: 29/11/2026

## De qué va
Práctica "Ampliación de la aplicación de gasolinera con MySQL", Acceso a Datos, 2.º DAM. Fase 1: diseño relacional, modelo Java (más de 15 clases), cuatro scripts SQL (esquema, triggers, datos, comprobaciones) con un trigger obligatorio de cambios de precio, y entrega ordenada en repositorio. Sin diagrama entidad-relación.
Regla general: todas las tablas llevan como clave primaria un único entero autoincremental; los códigos de negocio son UNIQUE.

## Cómo quiero trabajar
- Paso a paso, un tema cada vez, mensajes cortos y palabras sencillas (explicar los términos técnicos con un ejemplo).
- Cada tabla o decisión con la frase del enunciado de la que sale. Si es una suposición, decirlo.
- Decidimos en conjunto: dar opciones con pegas, sin darme la razón por sistema. Puedo elegir otra opción si me encaja más.
- Preguntarme si lo entiendo antes de seguir.
- Hacer las uniones entre tablas a medida que se crea cada tabla.

## Avance
Bloques: 1 Estaciones y surtidores (**hecho y cerrado**) · 2 Personal · 3 Clientes y tarjetas · 4 Productos · 5 Proveedores · 6 Campañas · 7 Ventas y pagos · 8 Devoluciones · 9 Incidencias · 10 Cambios de precio (trigger).

Bloque 1: 4 tablas (`estacion`, `tipo_combustible`, `configuracion_facturacion`, `surtidor`). Detalle en `01_esquema.sql`, motivos en `justificaciones.md`.
Decisiones de estilo que valen para todo el diseño:
- Textos `VARCHAR` (el teléfono también), fechas `DATE`, enteros sin signo cuando no puede haber negativos.
- Claves foráneas con `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`: se conserva el rastro de lo ocurrido.
- Una tabla solo apunta a otra que ya existe: se crean primero las "madre".
- Base de datos llamada `gasolinera`.

## Pendientes y próximos pasos
Al empezar la sesión: recordarme en pocas líneas lo hecho y empezar por la primera tarea de esta lista.

1. Empezar el bloque 2: personal (funciones, periodos, supervisión).
2. Reglas que la base de datos no garantiza sola, para la fase 2: estación sin ficha (alta en una transacción) y último surtidor de una estación.
3. En el bloque de ventas: la referencia de ticket debe ser única en toda la empresa, aunque las series y contadores sean por estación. Ver cómo encaja y calcular su longitud (serie + guion + número).
4. Apuntar según ocurra tres intervenciones de la IA (qué pedí, qué propuso, qué cambié, cómo lo comprobé) para `AUDITORIA_IA.odt`.
5. Más adelante: diccionario de datos, lista de reglas (garantizada / pendiente), modelo Java, scripts 02-04, README.md, AGENTS.md. Los depósitos y suministros de combustible quedan fuera del encargo.
