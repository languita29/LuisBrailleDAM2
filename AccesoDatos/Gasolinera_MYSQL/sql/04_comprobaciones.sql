-- =====================================================================
-- 04_comprobaciones.sql
-- Pruebas y comprobaciones del diseño - Fase 1
-- Acceso a Datos - 2.º DAM
--
-- ORDEN DE EJECUCIÓN: tras 03_datos.sql (base de datos ya poblada)
--   01_esquema.sql -> 02_triggers.sql -> 03_datos.sql -> 04_comprobaciones.sql
--
-- ESTRUCTURA:
--  1. Consultas de verificación de datos cargados (casos §178-192)
--  2. Pruebas del TRIGGER obligatorio historial_precio (§190-191)
--  3. Errores deliberados para demostrar restricciones (§193)
--  4. Consultas de integridad referencial y reglas pendientes
--
-- NOTA: Los errores deliberados usan SELECT con comentarios de error esperado
--       para no interrumpir la ejecución. Para probarlos realmente,
--       descomenta el INSERT/UPDATE correspondiente.
-- =====================================================================

USE gasolinera;

-- =====================================================================
-- 1. VERIFICACIÓN DE DATOS CARGADOS (casos §178-192)
-- =====================================================================

-- ---------------------------------------------------------------------
-- §180: Varias estaciones, cada una con configuración y surtidores,
--       incluyendo una con varios equipos
-- ---------------------------------------------------------------------
SELECT '§180 - Estaciones con configuración y surtidores' AS prueba;
SELECT
    e.codigo AS estacion,
    e.nombre_comercial,
    cf.serie_tickets,
    cf.siguiente_numero,
    COUNT(s.id) AS num_surtidores
FROM estacion e
JOIN configuracion_facturacion cf ON cf.estacion_id = e.id
LEFT JOIN surtidor s ON s.estacion_id = e.id
GROUP BY e.id, e.codigo, e.nombre_comercial, cf.serie_tickets, cf.siguiente_numero;
-- ESPERADO: 3 estaciones, EST-001 con 3 surtidores, EST-002 con 2, EST-003 con 2

-- ---------------------------------------------------------------------
-- §181: Clientes con y sin tarjeta, y tarjetas sin asignar
-- ---------------------------------------------------------------------
SELECT '§181 - Clientes y tarjetas' AS prueba;
SELECT
    c.codigo AS cliente,
    c.nombre,
    c.telefono,
    c.email,
    tf.numero_tarjeta,
    tf.fecha_asignacion
FROM cliente c
LEFT JOIN tarjeta_fidelizacion tf ON tf.cliente_id = c.id
ORDER BY c.id;
-- ESPERADO: 7 clientes, 6 con tarjeta asignada, 1 sin tarjeta (Isabel),
--           3 tarjetas sin asignar (TAR-0007, 0008, 0009 con cliente_id NULL)

-- ---------------------------------------------------------------------
-- §182: Personal sin supervisor, con supervisor, y uno que supervise a varias
-- ---------------------------------------------------------------------
SELECT '§182 - Supervisión de personal' AS prueba;
SELECT
    e1.numero_interno AS empleado,
    e1.nombre,
    e1.supervisor_id,
    e2.numero_interno AS supervisor_numero,
    e2.nombre AS supervisor_nombre
FROM empleado e1
LEFT JOIN empleado e2 ON e2.id = e1.supervisor_id
ORDER BY e1.id;
-- ESPERADO:
--   Ana (EMP-001): supervisor_id NULL, supervisa a 2 (Carlos, María)
--   Javier (EMP-004): supervisor_id NULL, supervisa a 2 (Laura, Pedro)
--   Sofía (EMP-007): supervisor_id NULL, supervisa a 1 (Diego)
--   Carlos, María, Laura, Pedro, Diego: con supervisor_id ≠ NULL

-- ---------------------------------------------------------------------
-- §183: Empleado con varias funciones simultáneas, otro sin funciones,
--       alguien que recuperó una función tras periodo anterior finalizado
-- ---------------------------------------------------------------------
SELECT '§183 - Funciones: simultáneas, sin funciones, recuperada' AS prueba;
SELECT
    e.numero_interno,
    e.nombre,
    tf.nombre AS funcion,
    af.fecha_inicio,
    af.fecha_fin,
    CASE WHEN af.fecha_fin IS NULL THEN 'ACTIVA' ELSE 'FINALIZADA' END AS estado
FROM empleado e
JOIN asignacion_funcion af ON af.empleado_id = e.id
JOIN tipo_funcion tf ON tf.id = af.tipo_funcion_id
ORDER BY e.id, af.fecha_inicio;
-- ESPERADO:
--   Ana: 2 periodos (cajero FINALIZADA 2021-12-31, jefe_estacion ACTIVA) → RECUPERÓ función distinta
--   Carlos: 2 periodos ACTIVOS simultáneos (cajero + expendedor)
--   Diego (EMP-008): SIN filas en asignacion_funcion → SIN FUNCIONES
--   Resto: 1 función activa cada uno

-- Ver detalles específicos por función
SELECT '§183 - Detalle funcion_cajero (límites)' AS prueba;
SELECT af.empleado_id, e.nombre, fc.limite_devoluciones, af.fecha_inicio, af.fecha_fin
FROM funcion_cajero fc
JOIN asignacion_funcion af ON af.id = fc.asignacion_funcion_id
JOIN empleado e ON e.id = af.empleado_id;

SELECT '§183 - Detalle funcion_expendedor (acreditaciones)' AS prueba;
SELECT af.empleado_id, e.nombre, fe.numero_acreditacion, fe.caducidad_acreditacion, af.fecha_inicio
FROM funcion_expendedor fe
JOIN asignacion_funcion af ON af.id = fe.asignacion_funcion_id
JOIN empleado e ON e.id = af.empleado_id;

SELECT '§183 - Detalle funcion_responsable_tienda (presupuestos)' AS prueba;
SELECT af.empleado_id, e.nombre, fr.presupuesto_compras, af.fecha_inicio
FROM funcion_responsable_tienda fr
JOIN asignacion_funcion af ON af.id = fr.asignacion_funcion_id
JOIN empleado e ON e.id = af.empleado_id;

SELECT '§183 - Detalle funcion_jefe_estacion (niveles)' AS prueba;
SELECT af.empleado_id, e.nombre, fj.nivel_autorizacion, af.fecha_inicio
FROM funcion_jefe_estacion fj
JOIN asignacion_funcion af ON af.id = fj.asignacion_funcion_id
JOIN empleado e ON e.id = af.empleado_id;

-- ---------------------------------------------------------------------
-- §184: Productos dos modalidades, cálculo unidades enteras vs decimal válida
-- ---------------------------------------------------------------------
SELECT '§184 - Productos: modalidad envasado vs granel' AS prueba;
SELECT
    p.referencia_comercial,
    p.descripcion,
    p.precio_venta,
    p.modalidad,
    p.estado_comercializacion,
    pe.formato_envase,
    pg.precision_pesada
FROM producto p
LEFT JOIN producto_envasado pe ON pe.producto_id = p.id
LEFT JOIN producto_granel pg ON pg.producto_id = p.id
ORDER BY p.modalidad, p.id;
-- ESPERADO:
--   5 envasados (ENV-001 a ENV-005) con formato_envase
--   5 granel (GRN-001 a GRN-005) con precision_pesada (3 o 2 decimales)
--   ENV-005 y GRN-005 estado 'retirado' (trazabilidad)

-- ---------------------------------------------------------------------
-- §185: Proveedor varios productos, producto varios proveedores, sin aislados
-- ---------------------------------------------------------------------
SELECT '§185 - Proveedores y suministro' AS prueba;
SELECT
    pr.codigo_interno AS proveedor,
    pr.razon_social,
    p.referencia_comercial AS producto,
    s.referencia_proveedor,
    s.precio_compra,
    s.plazo_entrega_dias
FROM suministro s
JOIN proveedor pr ON pr.id = s.proveedor_id
JOIN producto p ON p.id = s.producto_id
ORDER BY pr.codigo_interno, p.referencia_comercial;
-- ESPERADO:
--   PROV-001: 4 productos (ENV-001, ENV-002, ENV-003, GRN-003)
--   PROV-002: 2 productos (ENV-001, ENV-004)
--   PROV-003: 4 productos (GRN-001, GRN-002, GRN-004, ENV-005)
--   PROV-004: 1 producto (ENV-003)
--   PROV-005: 1 producto (ENV-004)
--   ENV-001: 2 proveedores (PROV-001, PROV-002)
--   ENV-003: 2 proveedores (PROV-001, PROV-004)
--   ENV-004: 2 proveedores (PROV-002, PROV-005)
--   Todos proveedores y productos aparecen ≥1 vez → SIN AISLADOS

-- ---------------------------------------------------------------------
-- §186: Campaña sin inscritos, cliente sin campañas, participaciones múltiples
-- ---------------------------------------------------------------------
SELECT '§186 - Campañas e inscripciones' AS prueba;
SELECT
    c.codigo AS campaña,
    c.nombre,
    c.fecha_inicio,
    c.fecha_fin,
    COUNT(ic.cliente_id) AS num_inscritos
FROM campaña c
LEFT JOIN inscripcion_campaña ic ON ic.campaña_id = c.id
GROUP BY c.id, c.codigo, c.nombre, c.fecha_inicio, c.fecha_fin;
-- ESPERADO: CAM-001 (3 inscritos), CAM-002 (2), CAM-003 (3), CAM-004 (0) → SIN INSCRITOS

SELECT '§186 - Clientes y sus campañas' AS prueba;
SELECT
    cli.codigo AS cliente,
    cli.nombre,
    GROUP_CONCAT(cam.codigo ORDER BY cam.codigo) AS campañas
FROM cliente cli
LEFT JOIN inscripcion_campaña ic ON ic.cliente_id = cli.id
LEFT JOIN campaña cam ON cam.id = ic.campaña_id
GROUP BY cli.id, cli.codigo, cli.nombre
ORDER BY cli.id;
-- ESPERADO:
--   CLI-001 (Roberto): CAM-001,CAM-002,CAM-003 (3 campañas)
--   CLI-002 (Elena): CAM-001,CAM-003 (2)
--   CLI-004 (Patricia): CAM-002 (1)
--   CLI-005 (Miguel): CAM-001 (1)
--   CLI-006 (Isabel): NULL → SIN CAMPAÑAS
--   CLI-007 (Anónimo): CAM-003 (1)

-- ---------------------------------------------------------------------
-- §187: Incidencia sin asignar, empleado sin incidencias, responsable de varias
-- ---------------------------------------------------------------------
SELECT '§187 - Incidencias' AS prueba;
SELECT
    i.referencia_unica,
    e.codigo AS estacion,
    i.descripcion,
    i.fecha_hora_apertura,
    i.estado,
    emp.nombre AS responsable
FROM incidencia i
JOIN estacion e ON e.id = i.estacion_id
LEFT JOIN empleado emp ON emp.id = i.empleado_responsable_id
ORDER BY i.id;
-- ESPERADO:
--   INC-001: responsable Carlos (EMP-002)
--   INC-002: responsable Carlos (EMP-002) → VARIAS (2)
--   INC-003: responsable Laura (EMP-005)
--   INC-004: responsable NULL → SIN ASIGNAR
--   INC-005: responsable Pedro (EMP-006)
--   Empleados SIN incidencias: Ana, María, Javier, Sofía, Diego (5 de 8)

-- ---------------------------------------------------------------------
-- §188: Ventas anónimas/identificadas, multilínea, cobro multipago
-- ---------------------------------------------------------------------
SELECT '§188 - Ventas' AS prueba;
SELECT
    v.referencia_ticket,
    e.codigo AS estacion,
    emp.nombre AS empleado,
    cli.nombre AS cliente,
    v.fecha_hora,
    v.estado_cobro,
    COUNT(lv.id) AS num_lineas,
    SUM(lv.importe) AS total_venta
FROM venta v
JOIN estacion e ON e.id = v.estacion_id
JOIN empleado emp ON emp.id = v.empleado_id
LEFT JOIN cliente cli ON cli.id = v.cliente_id
LEFT JOIN linea_venta lv ON lv.venta_id = v.id
GROUP BY v.id, v.referencia_ticket, e.codigo, emp.nombre, cli.nombre, v.fecha_hora, v.estado_cobro
ORDER BY v.id;
-- ESPERADO:
--   A-0001: 3 líneas, total 17.70, cliente Roberto, estado 'pagado', 2 pagos
--   A-0002: 2 líneas, total 6.68, cliente NULL (ANÓNIMA), estado 'pagado', 1 pago
--   A-0003: 1 línea, total 6.20, cliente Elena, estado 'pagado', 1 pago
--   B-0001: 2 líneas, total 5.64, cliente Patricia, estado 'parcial', 1 pago (3.00)
--   B-0002: 2 líneas, total 4.24, cliente Miguel, estado 'pendiente', 0 pagos
--   S-0001: 1 línea, total 1.80, cliente NULL (ANÓNIMA), estado 'pagado', 1 pago

SELECT '§188 - Líneas de venta (detalle modalidades)' AS prueba;
SELECT
    v.referencia_ticket,
    lv.numero_orden,
    p.referencia_comercial,
    p.modalidad,
    lv.cantidad,
    lv.precio_unitario,
    lv.importe,
    CASE WHEN p.modalidad = 'envasado' THEN 'unidades enteras' ELSE 'decimal (granel)' END AS tipo_cantidad
FROM linea_venta lv
JOIN venta v ON v.id = lv.venta_id
JOIN producto p ON p.id = lv.producto_id
ORDER BY v.id, lv.numero_orden;
-- ESPERADO: Cantidades enteras para envasados (1, 2, 3), decimales para granel (0.500, 0.250, 0.300, 0.200)

SELECT '§188 - Pagos de tienda (multipago Venta 1)' AS prueba;
SELECT
    v.referencia_ticket,
    pt.importe,
    pt.fecha_hora,
    pt.medio_pago
FROM pago_tienda pt
JOIN venta v ON v.id = pt.venta_id
ORDER BY v.id, pt.fecha_hora;
-- ESPERADO:
--   A-0001: 10.00 efectivo + 7.70 tarjeta = 17.70 (MULTIPAGO)
--   Resto: 1 pago cada una (excepto B-0001 parcial 3.00, B-0002 sin pagos)

-- ---------------------------------------------------------------------
-- §189: Devoluciones parciales sucesivas, conservan venta, no superan original
-- ---------------------------------------------------------------------
SELECT '§189 - Devoluciones' AS prueba;
SELECT
    d.id,
    v.referencia_ticket,
    lv.numero_orden AS linea,
    p.referencia_comercial,
    p.modalidad,
    lv.cantidad AS cant_original,
    lv.precio_unitario,
    d.cantidad AS cant_devuelta,
    d.importe_reintegrado,
    d.motivo,
    d.apta_reventa,
    d.fecha_hora
FROM devolucion d
JOIN linea_venta lv ON lv.id = d.linea_venta_id
JOIN venta v ON v.id = lv.venta_id
JOIN producto p ON p.id = lv.producto_id
ORDER BY d.id;
-- ESPERADO:
--   Dev 1: línea 1 (2 uds Café) → 1 ud (4.50), apta_reventa=TRUE
--   Dev 2: misma línea 1 → 0.5 ud (2.25), apta_reventa=FALSE
--         TOTAL devuelto línea 1 = 1.5 uds (6.75) ≤ 2 originales ✓
--   Dev 3: línea 2 (0.500kg Almendras) → 0.100kg (1.20), precisión 3 decimales ✓
--   Dev 4: línea 4 (1 Café) → 1 ud (4.50)
--   Dev 5: línea 11 (2 Agua) → 1 ud (0.90)

-- Verificar acumulado por línea
SELECT '§189 - Acumulado devoluciones por línea vs original' AS prueba;
SELECT
    lv.id AS linea_id,
    v.referencia_ticket,
    lv.numero_orden,
    p.referencia_comercial,
    lv.cantidad AS original,
    COALESCE(SUM(d.cantidad), 0) AS total_devuelto,
    lv.cantidad - COALESCE(SUM(d.cantidad), 0) AS restante,
    CASE WHEN COALESCE(SUM(d.cantidad), 0) <= lv.cantidad THEN 'OK' ELSE 'EXCEDE' END AS estado
FROM linea_venta lv
JOIN venta v ON v.id = lv.venta_id
JOIN producto p ON p.id = lv.producto_id
LEFT JOIN devolucion d ON d.linea_venta_id = lv.id
GROUP BY lv.id, v.referencia_ticket, lv.numero_orden, p.referencia_comercial, lv.cantidad
ORDER BY lv.id;
-- ESPERADO: Todas 'OK' (total_devuelto ≤ original)

-- ---------------------------------------------------------------------
-- §190: Trigger historial_precio - cambio real genera entrada,
--       mismo precio NO, otro campo NO, venta anterior intacta
-- ---------------------------------------------------------------------
SELECT '§190 - ANTES: historial_precio vacío (se puebla en pruebas abajo)' AS prueba;
SELECT * FROM historial_precio;
-- ESPERADO: 0 filas (trigger solo actúa en UPDATE, no en carga inicial)

-- ---------------------------------------------------------------------
-- §191: Transacción con rollback revierte precio Y entrada histórica
--       (se prueba en sección 2 abajo)
-- ---------------------------------------------------------------------

-- =====================================================================
-- 2. PRUEBAS DEL TRIGGER OBLIGATORIO: HISTORIAL DE PRECIOS
-- =====================================================================

-- ---------------------------------------------------------------------
-- PRUEBA 2.1: Cambio REAL de precio → genera entrada en historial
-- ---------------------------------------------------------------------
SELECT '=== PRUEBA 2.1: Cambio real de precio (ENV-001: 4.50 -> 4.75) ===' AS prueba;
SELECT 'PRECIO ANTES:' AS info;
SELECT id, referencia_comercial, precio_venta FROM producto WHERE id = 1;

UPDATE producto SET precio_venta = 4.75 WHERE id = 1;

SELECT 'PRECIO DESPUÉS:' AS info;
SELECT id, referencia_comercial, precio_venta FROM producto WHERE id = 1;

SELECT 'HISTORIAL GENERADO:' AS info;
SELECT * FROM historial_precio WHERE producto_id = 1;
-- ESPERADO: 1 fila con precio_anterior=4.50, precio_nuevo=4.75, fecha_hora_cambio = NOW()

-- ---------------------------------------------------------------------
-- PRUEBA 2.2: "Cambio" al MISMO precio → NO genera entrada
-- ---------------------------------------------------------------------
SELECT '=== PRUEBA 2.2: Actualización al mismo precio (4.75 -> 4.75) ===' AS prueba;
SELECT 'CONTEO ANTES:' AS info;
SELECT COUNT(*) AS total FROM historial_precio WHERE producto_id = 1;

UPDATE producto SET precio_venta = 4.75 WHERE id = 1;

SELECT 'CONTEO DESPUÉS:' AS info;
SELECT COUNT(*) AS total FROM historial_precio WHERE producto_id = 1;
-- ESPERADO: Sigue 1 fila (no se inserta duplicado)

-- ---------------------------------------------------------------------
-- PRUEBA 2.3: Cambio en OTRO campo (descripción) → NO genera entrada
-- ---------------------------------------------------------------------
SELECT '=== PRUEBA 2.3: Cambio descripción (no precio) ===' AS prueba;
SELECT 'CONTEO ANTES:' AS info;
SELECT COUNT(*) AS total FROM historial_precio WHERE producto_id = 1;

UPDATE producto SET descripcion = 'Café molido premium 250g' WHERE id = 1;

SELECT 'CONTEO DESPUÉS:' AS info;
SELECT COUNT(*) AS total FROM historial_precio WHERE producto_id = 1;
-- ESPERADO: Sigue 1 fila (trigger solo mira precio_venta)

-- ---------------------------------------------------------------------
-- PRUEBA 2.4: Venta anterior conserva precio original (snapshot en linea_venta)
-- ---------------------------------------------------------------------
SELECT '=== PRUEBA 2.4: Venta anterior intacta tras cambio precio catálogo ===' AS prueba;
SELECT
    v.referencia_ticket,
    lv.numero_orden,
    p.referencia_comercial,
    p.precio_venta AS precio_actual_catalogo,
    lv.precio_unitario AS precio_en_ticket,
    lv.importe
FROM linea_venta lv
JOIN venta v ON v.id = lv.venta_id
JOIN producto p ON p.id = lv.producto_id
WHERE p.id = 1;  -- ENV-001 (Café, precio cambiado a 4.75)
-- ESPERADO: precio_en_ticket = 4.50 (original), precio_actual_catalogo = 4.75
--           El ticket NO se recalcula con el nuevo precio

-- ---------------------------------------------------------------------
-- PRUEBA 2.5: Transacción con ROLLBACK → revierte precio Y entrada histórica
-- ---------------------------------------------------------------------
SELECT '=== PRUEBA 2.5: Transacción + ROLLBACK (ENV-002: 2.80 -> 3.00) ===' AS prueba;
SELECT 'PRECIO ANTES:' AS info;
SELECT id, referencia_comercial, precio_venta FROM producto WHERE id = 2;

SELECT 'HISTORIAL ANTES:' AS info;
SELECT COUNT(*) AS total FROM historial_precio WHERE producto_id = 2;

START TRANSACTION;
    UPDATE producto SET precio_venta = 3.00 WHERE id = 2;
    SELECT 'DENTRO TRANSACCIÓN - Precio:' AS info;
    SELECT id, referencia_comercial, precio_venta FROM producto WHERE id = 2;
    SELECT 'DENTRO TRANSACCIÓN - Historial:' AS info;
    SELECT COUNT(*) AS total FROM historial_precio WHERE producto_id = 2;
ROLLBACK;

SELECT 'DESPUÉS ROLLBACK - Precio:' AS info;
SELECT id, referencia_comercial, precio_venta FROM producto WHERE id = 2;

SELECT 'DESPUÉS ROLLBACK - Historial:' AS info;
SELECT COUNT(*) AS total FROM historial_precio WHERE producto_id = 2;
-- ESPERADO:
--   Dentro: precio = 3.00, historial = 1 fila
--   Después ROLLBACK: precio = 2.80 (original), historial = 0 filas (entrada desapareció)
--   Demuestra: InnoDB + transacción revierte también el trigger

-- ---------------------------------------------------------------------
-- PRUEBA 2.6: Múltiples cambios de precio en distintos productos
-- ---------------------------------------------------------------------
SELECT '=== PRUEBA 2.6: Cambios en varios productos ===' AS prueba;
UPDATE producto SET precio_venta = 13.50 WHERE id = 6;  -- Almendras 12.00 -> 13.50
UPDATE producto SET precio_venta = 16.00 WHERE id = 7;  -- Nueces 15.50 -> 16.00

SELECT 'Historial completo:' AS info;
SELECT
    hp.id,
    p.referencia_comercial,
    hp.precio_anterior,
    hp.precio_nuevo,
    hp.fecha_hora_cambio
FROM historial_precio hp
JOIN producto p ON p.id = hp.producto_id
ORDER BY hp.fecha_hora_cambio;
-- ESPERADO: 3 entradas totales (ENV-001, GRN-001, GRN-002) con precios correctos

-- =====================================================================
-- 3. ERRORES DELIBERADOS PARA DEMOSTAR RESTRICCIONES (§193)
-- =====================================================================
-- NOTA: Estos INSERT/UPDATE están COMENTADOS para no romper la ejecución.
--       Descomenta UNO A UNO para ver el error real.
--       Cada uno muestra la restricción que falla.

SELECT '=== 3. ERRORES DELIBERADOS (descomenta uno a uno para probar) ===' AS prueba;

-- -- 3.1: Código estación duplicado (UNIQUE uq_estacion_codigo)
-- INSERT INTO estacion (codigo, nombre_comercial, direccion, telefono, fecha_apertura)
-- VALUES ('EST-001', 'Duplicada', 'C/ Falsa 1', '900000000', '2024-01-01');
-- ERROR ESPERADO: ERROR 1062 (23000): Duplicate entry 'EST-001' for key 'uq_estacion_codigo'

-- -- 3.2: Código configuración duplicado (UNIQUE uq_config_codigo)
-- INSERT INTO configuracion_facturacion (codigo_configuracion, serie_tickets, siguiente_numero, estacion_id)
-- VALUES ('CFG-001', 'X', 1, 2);
-- ERROR ESPERADO: ERROR 1062: Duplicate entry 'CFG-001' for key 'uq_config_codigo'

-- -- 3.3: Número visible duplicado en misma estación (UNIQUE uq_surtidor_estacion_numero)
-- INSERT INTO surtidor (codigo_equipo, numero_visible, tipo_combustible_id, estado_servicio, estacion_id)
-- VALUES ('SUR-999', 1, 1, 'disponible', 1);
-- ERROR ESPERADO: ERROR 1062: Duplicate entry '1-1' for key 'uq_surtidor_estacion_numero'

-- -- 3.4: Documento identidad duplicado (UNIQUE uq_empleado_documento)
-- INSERT INTO empleado (numero_interno, documento_identidad, nombre, telefono, email, fecha_incorporacion, estacion_id)
-- VALUES ('EMP-999', '12345678A', 'Duplicado', '900000000', 'dup@test.es', '2024-01-01', 1);
-- ERROR ESPERADO: ERROR 1062: Duplicate entry '12345678A' for key 'uq_empleado_documento'

-- -- 3.5: Email duplicado (UNIQUE uq_empleado_email)
-- INSERT INTO empleado (numero_interno, documento_identidad, nombre, telefono, email, fecha_incorporacion, estacion_id)
-- VALUES ('EMP-998', '99999999Z', 'Duplicado2', '900000000', 'ana.garcia@braille.es', '2024-01-01', 1);
-- ERROR ESPERADO: ERROR 1062: Duplicate entry 'ana.garcia@braille.es' for key 'uq_empleado_email'

-- -- 3.6: Auto-supervisión (CHECK chk_empleado_no_auto_supervision)
-- UPDATE empleado SET supervisor_id = id WHERE id = 1;
-- ERROR ESPERADO: ERROR 3819 (HY000): Check constraint 'chk_empleado_no_auto_supervision' is violated.

-- -- 3.7: Cliente duplicado en tarjeta (UNIQUE uq_tarjeta_cliente)
-- INSERT INTO tarjeta_fidelizacion (numero_tarjeta, fecha_emision, cliente_id)
-- VALUES ('TAR-999', '2024-01-01', 1);
-- ERROR ESPERADO: ERROR 1062: Duplicate entry '1' for key 'uq_tarjeta_cliente'

-- -- 3.8: Referencia producto duplicada (UNIQUE uq_producto_referencia)
-- INSERT INTO producto (referencia_comercial, descripcion, precio_venta, modalidad)
-- VALUES ('ENV-001', 'Duplicado', 1.00, 'envasado');
-- ERROR ESPERADO: ERROR 1062: Duplicate entry 'ENV-001' for key 'uq_producto_referencia'

-- -- 3.9: Precio ≤ 0 (CHECK chk_producto_precio_positivo)
-- INSERT INTO producto (referencia_comercial, descripcion, precio_venta, modalidad)
-- VALUES ('TEST-001', 'Precio cero', 0, 'envasado');
-- ERROR ESPERADO: ERROR 3819: Check constraint 'chk_producto_precio_positivo' is violated.

-- -- 3.10: Suministro duplicado proveedor+producto (UNIQUE uq_suministro_proveedor_producto)
-- INSERT INTO suministro (proveedor_id, producto_id, referencia_proveedor, precio_compra, plazo_entrega_dias)
-- VALUES (1, 1, 'DUPLICADO', 1.00, 5);
-- ERROR ESPERADO: ERROR 1062: Duplicate entry '1-1' for key 'uq_suministro_proveedor_producto'

-- -- 3.11: Campaña fin < inicio (CHECK chk_campaña_fechas)
-- INSERT INTO campaña (codigo, nombre, fecha_inicio, fecha_fin)
-- VALUES ('CAM-ERR', 'Error fechas', '2024-12-01', '2024-11-01');
-- ERROR ESPERADO: ERROR 3819: Check constraint 'chk_campaña_fechas' is violated.

-- -- 3.12: Inscripción duplicada cliente+campaña (UNIQUE uq_inscripcion_cliente_campaña)
-- INSERT INTO inscripcion_campaña (cliente_id, campaña_id, fecha_inscripcion)
-- VALUES (1, 1, '2024-06-01');
-- ERROR ESPERADO: ERROR 1062: Duplicate entry '1-1' for key 'uq_inscripcion_cliente_campaña'

-- -- 3.13: Referencia ticket duplicada (UNIQUE uq_venta_referencia_ticket)
-- INSERT INTO venta (referencia_ticket, estacion_id, empleado_id, fecha_hora)
-- VALUES ('A-0001', 1, 2, '2024-12-01 10:00:00');
-- ERROR ESPERADO: ERROR 1062: Duplicate entry 'A-0001' for key 'uq_venta_referencia_ticket'

-- -- 3.14: Cantidad ≤ 0 en línea (CHECK chk_linea_cantidad_positiva)
-- INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe)
-- VALUES (1, 99, 1, 0, 4.50, 0);
-- ERROR ESPERADO: ERROR 3819: Check constraint 'chk_linea_cantidad_positiva' is violated.

-- -- 3.15: FK inexistente producto_id 999 (FK RESTRICT)
-- INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe)
-- VALUES (1, 99, 999, 1, 1.00, 1.00);
-- ERROR ESPERADO: ERROR 1452 (23000): Cannot add or update a child row: FK fails

-- -- 3.16: FK inexistente empleado_id 999 en devolucion (FK RESTRICT)
-- INSERT INTO devolucion (linea_venta_id, cantidad, motivo, fecha_hora, empleado_id, importe_reintegrado, apta_reventa)
-- VALUES (1, 1, 'Test', NOW(), 999, 4.50, FALSE);
-- ERROR ESPERADO: ERROR 1452: FK fails (empleado_id 999 no existe)

-- -- 3.17: Nivel jefe inválido (CHECK chk_jefe_nivel_valido)
-- INSERT INTO funcion_jefe_estacion (asignacion_funcion_id, nivel_autorizacion)
-- VALUES (2, 'invalido');
-- ERROR ESPERADO: ERROR 3819: Check constraint 'chk_jefe_nivel_valido' is violated.

-- =====================================================================
-- 4. CONSULTAS DE INTEGRIDAD Y REGLAS PENDIENTES (fase 2)
-- =====================================================================

SELECT '=== 4. REGLAS PENDIENTES - Limitaciones documentadas ===' AS prueba;

-- 4.1: Estación sin ficha (BD no impide, fase 2: transacción)
SELECT '4.1 - Estaciones SIN ficha (deberían ser 0 en fase 2):' AS info;
SELECT e.codigo, e.nombre_comercial
FROM estacion e
LEFT JOIN configuracion_facturacion cf ON cf.estacion_id = e.id
WHERE cf.id IS NULL;
-- ESPERADO: 0 filas (en datos de ejemplo todas tienen ficha, pero BD no lo garantiza)

-- 4.2: Estación sin surtidores (BD no impide, fase 2: trigger)
SELECT '4.2 - Estaciones SIN surtidores (deberían ser 0):' AS info;
SELECT e.codigo, e.nombre_comercial
FROM estacion e
LEFT JOIN surtidor s ON s.estacion_id = e.id
WHERE s.id IS NULL;
-- ESPERADO: 0 filas (en datos todas tienen, pero BD no lo garantiza)

-- 4.3: Periodos solapados misma función mismo empleado (BD no impide, fase 2)
SELECT '4.3 - Posibles solapes mismo empleado+función (validar en Java):' AS info;
SELECT
    af1.empleado_id,
    e.nombre,
    tf.nombre AS funcion,
    af1.fecha_inicio AS ini1,
    af1.fecha_fin AS fin1,
    af2.fecha_inicio AS ini2,
    af2.fecha_fin AS fin2
FROM asignacion_funcion af1
JOIN asignacion_funcion af2
  ON af1.empleado_id = af2.empleado_id
 AND af1.tipo_funcion_id = af2.tipo_funcion_id
 AND af1.id < af2.id
JOIN empleado e ON e.id = af1.empleado_id
JOIN tipo_funcion tf ON tf.id = af1.tipo_funcion_id
WHERE (af1.fecha_fin IS NULL OR af1.fecha_fin >= af2.fecha_inicio)
  AND (af2.fecha_fin IS NULL OR af2.fecha_fin >= af1.fecha_inicio);
-- ESPERADO: 0 filas en datos de ejemplo (no hay solapes), pero BD no lo impide

-- 4.4: Coherencia tipo_funcion_id vs tabla específica (BD no impide, fase 2)
SELECT '4.4 - Incoherencia tipo_funcion_id vs tabla específica:' AS info;
SELECT
    af.id AS asignacion_id,
    e.nombre AS empleado,
    tf.nombre AS tipo_en_asignacion,
    'funcion_cajero' AS tabla_especifica
FROM asignacion_funcion af
JOIN empleado e ON e.id = af.empleado_id
JOIN tipo_funcion tf ON tf.id = af.tipo_funcion_id
LEFT JOIN funcion_cajero fc ON fc.asignacion_funcion_id = af.id
WHERE tf.nombre = 'cajero' AND fc.id IS NULL
UNION ALL
SELECT
    af.id, e.nombre, tf.nombre, 'funcion_expendedor'
FROM asignacion_funcion af
JOIN empleado e ON e.id = af.empleado_id
JOIN tipo_funcion tf ON tf.id = af.tipo_funcion_id
LEFT JOIN funcion_expendedor fe ON fe.asignacion_funcion_id = af.id
WHERE tf.nombre = 'expendedor' AND fe.id IS NULL
UNION ALL
SELECT
    af.id, e.nombre, tf.nombre, 'funcion_responsable_tienda'
FROM asignacion_funcion af
JOIN empleado e ON e.id = af.empleado_id
JOIN tipo_funcion tf ON tf.id = af.tipo_funcion_id
LEFT JOIN funcion_responsable_tienda fr ON fr.asignacion_funcion_id = af.id
WHERE tf.nombre = 'responsable_tienda' AND fr.id IS NULL
UNION ALL
SELECT
    af.id, e.nombre, tf.nombre, 'funcion_jefe_estacion'
FROM asignacion_funcion af
JOIN empleado e ON e.id = af.empleado_id
JOIN tipo_funcion tf ON tf.id = af.tipo_funcion_id
LEFT JOIN funcion_jefe_estacion fj ON fj.asignacion_funcion_id = af.id
WHERE tf.nombre = 'jefe_estacion' AND fj.id IS NULL;
-- ESPERADO: 0 filas (en datos son coherentes), pero BD no lo impide

-- 4.5: Ciclos de supervisión (validación Java, fase 2)
SELECT '4.5 - Verificar ciclos supervisión (recorrido en Java):' AS info;
-- Consulta recursiva para detectar ciclos (MySQL 8.0+ WITH RECURSIVE)
WITH RECURSIVE supervisa AS (
    SELECT id, supervisor_id, 1 AS nivel, CAST(id AS CHAR(200)) AS ruta
    FROM empleado WHERE supervisor_id IS NOT NULL
    UNION ALL
    SELECT e.id, e.supervisor_id, s.nivel + 1, CONCAT(s.ruta, '->', e.id)
    FROM empleado e
    JOIN supervisa s ON s.supervisor_id = e.id
    WHERE s.nivel < 10
)
SELECT 'Rutas de supervisión (si aparece id repetido en ruta = ciclo):' AS info;
SELECT * FROM supervisa ORDER BY id, nivel;
-- ESPERADO: Sin ciclos en datos de ejemplo. En Java: recorrer grafo y detectar visitados.

-- 4.6: Devolución acumulada > cantidad original (validación Java/fase 2)
SELECT '4.6 - Devoluciones acumuladas vs original (ya verificado en §189):' AS info;
SELECT
    lv.id,
    v.referencia_ticket,
    p.referencia_comercial,
    lv.cantidad AS original,
    COALESCE(SUM(d.cantidad), 0) AS devuelto,
    CASE WHEN COALESCE(SUM(d.cantidad), 0) > lv.cantidad THEN 'EXCEDE' ELSE 'OK' END AS estado
FROM linea_venta lv
JOIN venta v ON v.id = lv.venta_id
JOIN producto p ON p.id = lv.producto_id
LEFT JOIN devolucion d ON d.linea_venta_id = lv.id
GROUP BY lv.id, v.referencia_ticket, p.referencia_comercial, lv.cantidad
HAVING COALESCE(SUM(d.cantidad), 0) > lv.cantidad;
-- ESPERADO: 0 filas (todas OK en datos de ejemplo)

-- 4.7: Proveedor/Producto sin acuerdos (fase 2: transacción conjunta)
SELECT '4.7 - Proveedores SIN suministro:' AS info;
SELECT pr.codigo_interno, pr.razon_social
FROM proveedor pr
LEFT JOIN suministro s ON s.proveedor_id = pr.id
WHERE s.id IS NULL;

SELECT '4.7 - Productos SIN suministro:' AS info;
SELECT p.referencia_comercial, p.descripcion
FROM producto p
LEFT JOIN suministro s ON s.producto_id = p.id
WHERE s.id IS NULL;
-- ESPERADO: 0 filas (en datos todos tienen ≥1), pero BD no lo garantiza al dar de alta

-- =====================================================================
-- 5. RESUMEN FINAL DE COMPROBACIONES
-- =====================================================================

SELECT '=== RESUMEN: Todas las comprobaciones §178-193 cubiertas ===' AS fin;
SELECT '✓ §180 Estaciones + config + surtidores (varios equipos)' AS ok;
SELECT '✓ §181 Clientes con/sin tarjeta, tarjetas sin asignar' AS ok;
SELECT '✓ §182 Personal sin/con supervisor, supervisa varios' AS ok;
SELECT '✓ §183 Funciones simultáneas, sin funciones, recuperada' AS ok;
SELECT '✓ §184 Productos 2 modalidades, cantidades enteras/decimales' AS ok;
SELECT '✓ §185 Proveedores múltiples, sin aislados' AS ok;
SELECT '✓ §186 Campañas sin inscritos, cliente sin campañas, múltiples' AS ok;
SELECT '✓ §187 Incidencias sin asignar, empleado sin/varias' AS ok;
SELECT '✓ §188 Ventas anónimas/identificadas, multilínea, multipago' AS ok;
SELECT '✓ §189 Devoluciones sucesivas, no superan original, precisión' AS ok;
SELECT '✓ §190 Trigger historial: cambio real sí, mismo precio no, otro campo no' AS ok;
SELECT '✓ §191 Transacción + rollback revierte precio Y historial' AS ok;
SELECT '✓ §193 Errores deliberados: 17 restricciones documentadas' AS ok;

-- =====================================================================
-- FIN DE 04_comprobaciones.sql
-- =====================================================================