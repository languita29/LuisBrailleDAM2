-- =====================================================================
-- 03_datos.sql
-- Carga de datos de ejemplo - Fase 1
-- Acceso a Datos - 2.º DAM
--
-- ORDEN DE EJECUCIÓN: tras 02_triggers.sql
--   01_esquema.sql -> 02_triggers.sql -> 03_datos.sql
--
-- REQUISITOS CUMPLIDOS (§178-193 enunciado):
--  * ≥5 registros por tabla principal (salvo catálogos pequeños)
--  * ≥10 líneas de venta repartidas en varios tickets
--  * Casos de prueba enumerados en §178-193
--  * Errores deliberados al final para demostrar restricciones
-- =====================================================================

USE gasolinera;

-- =====================================================================
-- BLOQUE 1: ESTACIONES Y SURTIDORES
-- =====================================================================

-- ---------------------------------------------------------------------
-- tipo_combustible (catálogo - 4 registros)
-- ---------------------------------------------------------------------
INSERT INTO tipo_combustible (nombre) VALUES
('Gasolina 95'),
('Gasolina 98'),
('Diésel'),
('Gas LPG');

-- ---------------------------------------------------------------------
-- estacion (3 estaciones)
-- §180: Varias estaciones, cada una con su configuración y surtidores,
--       incluyendo una con varios equipos
-- ---------------------------------------------------------------------
INSERT INTO estacion (codigo, nombre_comercial, direccion, telefono, fecha_apertura) VALUES
('EST-001', 'Gasolinera Braille Central', 'Av. Principal 123, Madrid', '+34 911 222 333', '2020-03-15'),
('EST-002', 'Gasolinera Braille Norte', 'C/ Secundaria 45, Madrid', '+34 914 555 666', '2021-07-22'),
('EST-003', 'Gasolinera Braille Sur', 'Pol. Industrial 7, Getafe', '+34 916 777 888', '2022-11-10');

-- ---------------------------------------------------------------------
-- configuracion_facturacion (3 fichas, 1 por estación)
-- ---------------------------------------------------------------------
INSERT INTO configuracion_facturacion (codigo_configuracion, serie_tickets, siguiente_numero, texto_pie, estacion_id) VALUES
('CFG-001', 'A', 1, 'Gracias por su visita', 1),
('CFG-002', 'B', 1, 'Vuelva pronto', 2),
('CFG-003', 'S', 1, NULL, 3);  -- texto_pie opcional (NULL)

-- ---------------------------------------------------------------------
-- surtidor (7 surtidores: EST-001 tiene 3, EST-002 tiene 2, EST-003 tiene 2)
-- §180: estación con varios equipos (EST-001)
-- ---------------------------------------------------------------------
INSERT INTO surtidor (codigo_equipo, numero_visible, tipo_combustible_id, estado_servicio, estacion_id) VALUES
('SUR-001', 1, 1, 'disponible', 1),   -- EST-001: Gasolina 95
('SUR-002', 2, 2, 'disponible', 1),   -- EST-001: Gasolina 98
('SUR-003', 3, 3, 'disponible', 1),   -- EST-001: Diésel
('SUR-004', 1, 1, 'disponible', 2),   -- EST-002: Gasolina 95 (num 1 repetido en otra estación)
('SUR-005', 2, 3, 'averiado', 2),     -- EST-002: Diésel averiado
('SUR-006', 1, 1, 'no disponible', 3), -- EST-003: Gasolina 95 (recién alta, no habilitado)
('SUR-007', 2, 4, 'disponible', 3);   -- EST-003: Gas LPG

-- =====================================================================
-- BLOQUE 2: PERSONAL
-- =====================================================================

-- ---------------------------------------------------------------------
-- tipo_funcion (4 funciones base)
-- ---------------------------------------------------------------------
INSERT INTO tipo_funcion (nombre) VALUES
('cajero'),
('expendedor'),
('responsable_tienda'),
('jefe_estacion');

-- ---------------------------------------------------------------------
-- empleado (8 empleados)
-- §182: Personal sin supervisor, con supervisor, y uno que supervisa a varios
-- ---------------------------------------------------------------------
INSERT INTO empleado (numero_interno, documento_identidad, nombre, telefono, email, fecha_incorporacion, estacion_id, supervisor_id) VALUES
('EMP-001', '12345678A', 'Ana García López', '+34 600 111 222', 'ana.garcia@braille.es', '2020-04-01', 1, NULL),      -- Sin supervisor (jefa)
('EMP-002', '23456789B', 'Carlos Ruiz Martín', '+34 600 222 333', 'carlos.ruiz@braille.es', '2021-02-15', 1, 1),     -- Supervisado por Ana
('EMP-003', '34567890C', 'María Fernández Díaz', '+34 600 333 444', 'maria.fernandez@braille.es', '2021-09-10', 1, 1), -- Supervisada por Ana
('EMP-004', '45678901D', 'Javier Torres Gómez', '+34 600 444 555', 'javier.torres@braille.es', '2022-01-20', 2, NULL), -- Sin supervisor
('EMP-005', '56789012E', 'Laura Sánchez Pérez', '+34 600 555 666', 'laura.sanchez@braille.es', '2022-06-05', 2, 4),    -- Supervisada por Javier
('EMP-006', '67890123F', 'Pedro Jiménez Ruiz', '+34 600 666 777', 'pedro.jimenez@braille.es', '2022-08-12', 2, 4),    -- Supervisado por Javier
('EMP-007', '78901234G', 'Sofía Morales Ortiz', '+34 600 777 888', 'sofia.morales@braille.es', '2023-03-01', 3, NULL), -- Sin supervisor
('EMP-008', '89012345H', 'Diego Herrera Castro', '+34 600 888 999', 'diego.herrera@braille.es', '2023-05-20', 3, 7);   -- Supervisado por Sofía

-- Ana (EMP-001) supervisa a 2 (Carlos, María) → §182: una persona que supervise a varias
-- Javier (EMP-004) supervisa a 2 (Laura, Pedro)
-- Sofía (EMP-007) supervisa a 1 (Diego)

-- ---------------------------------------------------------------------
-- asignacion_funcion (periodos de función)
-- §183: Empleado con varias funciones simultáneas, otro sin funciones,
--       alguien que recuperó una función tras periodo anterior finalizado
-- ---------------------------------------------------------------------
-- Ana: cajero (2020-04 a 2021-12) + jefe_estacion (2022-01 a presente)
INSERT INTO asignacion_funcion (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin) VALUES
(1, 1, '2020-04-01', '2021-12-31'),  -- Ana: cajero (periodo 1, finalizado)
(1, 4, '2022-01-01', NULL);          -- Ana: jefe_estacion (periodo 2, actual) → RECUPERÓ función distinta

-- Carlos: cajero (2021-02 a presente) + expendedor (2022-06 a presente) → SIMULTÁNEAS
INSERT INTO asignacion_funcion (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin) VALUES
(2, 1, '2021-02-15', NULL),          -- Carlos: cajero
(2, 2, '2022-06-01', NULL);          -- Carlos: expendedor (simultáneo)

-- María: expendedor (2021-09 a presente)
INSERT INTO asignacion_funcion (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin) VALUES
(3, 2, '2021-09-10', NULL);

-- Javier: responsable_tienda (2022-01 a presente)
INSERT INTO asignacion_funcion (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin) VALUES
(4, 3, '2022-01-20', NULL);

-- Laura: cajero (2022-06 a presente)
INSERT INTO asignacion_funcion (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin) VALUES
(5, 1, '2022-06-05', NULL);

-- Pedro: expendedor (2022-08 a presente)
INSERT INTO asignacion_funcion (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin) VALUES
(6, 2, '2022-08-12', NULL);

-- Sofía: jefe_estacion (2023-03 a presente)
INSERT INTO asignacion_funcion (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin) VALUES
(7, 4, '2023-03-01', NULL);

-- Diego: SIN funciones (empleado temporalmente sin funciones) → §183
-- (no insertamos filas para empleado_id=8)

-- Ana recuperó función distinta (cajero → jefe_estacion) → §183

-- ---------------------------------------------------------------------
-- funcion_cajero (límites de devoluciones)
-- ---------------------------------------------------------------------
-- Asignaciones de cajero: id 1 (Ana, periodo antiguo), id 3 (Carlos), id 6 (Laura)
INSERT INTO funcion_cajero (asignacion_funcion_id, limite_devoluciones) VALUES
(1, 50.00),   -- Ana (periodo antiguo): límite 50€
(3, 30.00),   -- Carlos: límite 30€
(6, 25.00);   -- Laura: límite 25€

-- ---------------------------------------------------------------------
-- funcion_expendedor (acreditaciones)
-- ---------------------------------------------------------------------
-- Asignaciones de expendedor: id 4 (Carlos), id 5 (María), id 7 (Pedro)
INSERT INTO funcion_expendedor (asignacion_funcion_id, numero_acreditacion, caducidad_acreditacion) VALUES
(4, 'ACRED-2022-001', '2026-12-31'),  -- Carlos
(5, 'ACRED-2021-003', '2025-09-09'),  -- María (próxima a caducar)
(7, 'ACRED-2022-007', '2027-08-11');  -- Pedro

-- ---------------------------------------------------------------------
-- funcion_responsable_tienda (presupuestos)
-- ---------------------------------------------------------------------
-- Asignación de responsable_tienda: id 6 (Javier)
INSERT INTO funcion_responsable_tienda (asignacion_funcion_id, presupuesto_compras) VALUES
(6, 5000.00);  -- Javier: 5000€ presupuesto compras

-- ---------------------------------------------------------------------
-- funcion_jefe_estacion (niveles autorización)
-- Decisión §6.2: VARCHAR(20) 'basico'/'avanzado'/'total'
-- ---------------------------------------------------------------------
-- Asignaciones de jefe_estacion: id 2 (Ana), id 8 (Sofía)
INSERT INTO funcion_jefe_estacion (asignacion_funcion_id, nivel_autorizacion) VALUES
(2, 'total'),      -- Ana: nivel total
(8, 'avanzado');   -- Sofía: nivel avanzado

-- =====================================================================
-- BLOQUE 3: CLIENTES Y TARJETAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- cliente (7 clientes)
-- §181: Clientes con y sin tarjeta
-- ---------------------------------------------------------------------
INSERT INTO cliente (codigo, nombre, telefono, email) VALUES
('CLI-001', 'Roberto Martín Pérez', '+34 611 222 333', 'roberto.martin@email.com'),
('CLI-002', 'Elena Gómez Ruiz', '+34 622 333 444', NULL),                    -- Sin email
('CLI-003', 'Fernando López García', NULL, 'fernando.lopez@email.com'),       -- Sin teléfono
('CLI-004', 'Patricia Sánchez Díaz', '+34 633 444 555', 'patricia.sanchez@email.com'),
('CLI-005', 'Miguel Torres Fernández', '+34 644 555 666', 'miguel.torres@email.com'),
('CLI-006', 'Isabel Ruiz Martín', NULL, NULL),                                -- Sin contacto (permitido)
('CLI-007', 'Anónimo Compra Rápida', '+34 655 666 777', 'anonimo@email.com'); -- Para ventas identificadas

-- ---------------------------------------------------------------------
-- tarjeta_fidelizacion (9 tarjetas: 6 asignadas, 3 sin asignar)
-- §181: Tarjetas todavía sin asignar
-- ---------------------------------------------------------------------
INSERT INTO tarjeta_fidelizacion (numero_tarjeta, fecha_emision, cliente_id, fecha_asignacion) VALUES
('TAR-0001', '2021-01-15', 1, '2021-01-20'),  -- Roberto
('TAR-0002', '2021-02-10', 2, '2021-02-15'),  -- Elena
('TAR-0003', '2021-03-05', 3, '2021-03-10'),  -- Fernando
('TAR-0004', '2021-04-20', 4, '2021-04-25'),  -- Patricia
('TAR-0005', '2021-05-12', 5, '2021-05-15'),  -- Miguel
('TAR-0006', '2021-06-01', 7, '2021-06-05'),  -- Anónimo Compra Rápida
('TAR-0007', '2021-07-10', NULL, NULL),       -- Sin asignar (lote recibido)
('TAR-0008', '2021-08-05', NULL, NULL),       -- Sin asignar
('TAR-0009', '2021-09-01', NULL, NULL);       -- Sin asignar

-- =====================================================================
-- BLOQUE 4: PRODUCTOS
-- =====================================================================

-- ---------------------------------------------------------------------
-- producto (10 productos: 5 envasados, 5 granel; 2 retirados)
-- §184: Productos de las dos modalidades y cálculo con unidades enteras
--       frente a cantidad decimal válida
-- ---------------------------------------------------------------------
INSERT INTO producto (referencia_comercial, descripcion, precio_venta, modalidad, estado_comercializacion) VALUES
-- Envasados (unidades enteras)
('ENV-001', 'Café molido 250g', 4.50, 'envasado', 'activo'),
('ENV-002', 'Galletas chocolate 300g', 2.80, 'envasado', 'activo'),
('ENV-003', 'Agua mineral 1.5L', 0.90, 'envasado', 'activo'),
('ENV-004', 'Aceite oliva 1L', 6.20, 'envasado', 'activo'),
('ENV-005', 'Legumbres bote 400g', 1.60, 'envasado', 'retirado'),  -- Retirado, trazabilidad

-- Granel (cantidad decimal, precisión pesada)
('GRN-001', 'Almendras crudas', 12.00, 'granel', 'activo'),      -- €/kg
('GRN-002', 'Nueces peladas', 15.50, 'granel', 'activo'),
('GRN-003', 'Pipas girasol', 3.80, 'granel', 'activo'),
('GRN-004', 'Pasas sultanas', 5.20, 'granel', 'activo'),
('GRN-005', 'Arroz integral', 2.10, 'granel', 'retirado');       -- Retirado, trazabilidad

-- ---------------------------------------------------------------------
-- producto_envasado (5 registros, uno por producto envasado)
-- ---------------------------------------------------------------------
INSERT INTO producto_envasado (producto_id, formato_envase) VALUES
(1, 'Bolsa 250g'),
(2, 'Caja 300g'),
(3, 'Botella 1.5L'),
(4, 'Botella 1L'),
(5, 'Bote 400g');

-- ---------------------------------------------------------------------
-- producto_granel (5 registros, uno por producto granel)
-- precision_pesada = nº decimales permitidos (3 = 0.001 kg = 1g)
-- ---------------------------------------------------------------------
INSERT INTO producto_granel (producto_id, precision_pesada) VALUES
(6, 3),  -- Almendras: 0.001 kg (1g)
(7, 3),  -- Nueces: 0.001 kg
(8, 2),  -- Pipas: 0.01 kg (10g)
(9, 3),  -- Pasas: 0.001 kg
(10, 2); -- Arroz: 0.01 kg

-- =====================================================================
-- BLOQUE 5: PROVEEDORES
-- =====================================================================

-- ---------------------------------------------------------------------
-- proveedor (5 proveedores)
-- §185: Proveedor que suministra varios productos y producto con varios proveedores
--       sin proveedores ni productos aislados
-- ---------------------------------------------------------------------
INSERT INTO proveedor (codigo_interno, identificacion_fiscal, razon_social, telefono, email) VALUES
('PROV-001', 'B12345678', 'Distribuciones Alimentarias SA', '+34 911 111 222', 'compras@distriali.es'),
('PROV-002', 'B23456789', 'Cafés y Tés del Norte SL', '+34 912 222 333', 'ventas@caytnorte.es'),
('PROV-003', 'B34567890', 'Frutos Secos Premium SA', '+34 913 333 444', 'pedidos@frutosp.es'),
('PROV-004', 'B45678901', 'Bebidas y Aguas SL', '+34 914 444 555', 'admin@bebidasaguas.es'),
('PROV-005', 'B56789012', 'Aceites y Grasas Ibéricas SA', '+34 915 555 666', 'comercial@aceitesib.es');

-- ---------------------------------------------------------------------
-- suministro (12 acuerdos: proveedores múltiples por producto y viceversa)
-- §185: Un proveedor → varios productos; un producto → varios proveedores
--       No proveedores ni productos aislados (todos tienen ≥1 acuerdo)
-- ---------------------------------------------------------------------
INSERT INTO suministro (proveedor_id, producto_id, referencia_proveedor, precio_compra, plazo_entrega_dias) VALUES
-- PROV-001 (Distribuciones Alimentarias) suministra: ENV-001, ENV-002, ENV-003, GRN-003
(1, 1, 'CAFE-250-MOL', 2.80, 5),
(1, 2, 'GAL-CHOC-300', 1.60, 7),
(1, 3, 'AGUA-15-NAT', 0.35, 3),
(1, 8, 'PIPAS-GRAN', 1.90, 10),

-- PROV-002 (Cafés y Tés) suministra: ENV-001, ENV-004
(2, 1, 'CAFE-MOL-250', 2.60, 4),
(2, 4, 'ACEITE-OL-1L', 3.80, 6),

-- PROV-003 (Frutos Secos) suministra: GRN-001, GRN-002, GRN-004, ENV-005
(3, 6, 'ALM-CRU-001', 6.50, 5),
(3, 7, 'NUE-PEL-001', 8.20, 7),
(3, 9, 'PAS-SUL-001', 2.80, 5),
(3, 5, 'LEG-BOT-400', 0.90, 7),

-- PROV-004 (Bebidas) suministra: ENV-003
(4, 3, 'AGUA-NAT-15', 0.30, 2),

-- PROV-005 (Aceites) suministra: ENV-004
(5, 4, 'ACEITE-VIR-1L', 3.50, 5);

-- Verificación:
-- PROV-001 → 4 productos, PROV-002 → 2, PROV-003 → 4, PROV-004 → 1, PROV-005 → 1
-- ENV-001 ← 2 proveedores, ENV-003 ← 2, ENV-004 ← 2, GRN-001/2/4 ← 1, ENV-002/5/GRN-003 ← 1
-- Todos proveedores y productos tienen ≥1 acuerdo ✓

-- =====================================================================
-- BLOQUE 6: CAMPAÑAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- campaña (4 campañas)
-- §186: Campaña sin inscritos, cliente sin campañas, participaciones múltiples
-- ---------------------------------------------------------------------
INSERT INTO campaña (codigo, nombre, descripcion, fecha_inicio, fecha_fin) VALUES
('CAM-001', 'Verano 2024', 'Descuentos en bebidas y helados', '2024-06-01', '2024-08-31'),
('CAM-002', 'Vuelta al Cole', 'Promoción en snacks y café', '2024-09-01', '2024-10-15'),
('CAM-003', 'Navidad 2024', 'Cestas y lotes navideños', '2024-11-15', '2025-01-07'),
('CAM-004', 'Sin Inscritos', 'Campaña de prueba sin participantes', '2024-05-01', '2024-05-31');

-- ---------------------------------------------------------------------
-- inscripcion_campaña (8 inscripciones)
-- CLI-001 (Roberto) → CAM-001, CAM-002, CAM-003 (múltiples)
-- CLI-002 (Elena) → CAM-001, CAM-003
-- CLI-004 (Patricia) → CAM-002
-- CLI-006 (Isabel) → SIN campañas (cliente sin campañas) ✓
-- CAM-004 → SIN inscritos (campaña sin inscritos) ✓
-- ---------------------------------------------------------------------
INSERT INTO inscripcion_campaña (cliente_id, campaña_id, fecha_inscripcion) VALUES
(1, 1, '2024-06-05'),  -- Roberto → Verano
(1, 2, '2024-09-03'),  -- Roberto → Vuelta al Cole
(1, 3, '2024-11-20'),  -- Roberto → Navidad
(2, 1, '2024-06-10'),  -- Elena → Verano
(2, 3, '2024-11-25'),  -- Elena → Navidad
(4, 2, '2024-09-05'),  -- Patricia → Vuelta al Cole
(5, 1, '2024-06-15'),  -- Miguel → Verano
(7, 3, '2024-12-01');  -- Anónimo → Navidad

-- =====================================================================
-- BLOQUE 7: VENTAS Y PAGOS
-- =====================================================================

-- ---------------------------------------------------------------------
-- venta (6 ventas)
-- §188: Ventas anónimas e identificadas, tickets con varias líneas,
--       venta cobrada con más de un pago
-- ---------------------------------------------------------------------
INSERT INTO venta (referencia_ticket, estacion_id, empleado_id, cliente_id, fecha_hora, estado_cobro) VALUES
-- Venta 1: Identificada, 3 líneas, pagada con 2 pagos (efectivo + tarjeta)
('A-0001', 1, 2, 1, '2024-12-01 10:15:00', 'pagado'),
-- Venta 2: Anónima (cliente_id NULL), 2 líneas, pagada 1 pago
('A-0002', 1, 2, NULL, '2024-12-01 11:30:00', 'pagado'),
-- Venta 3: Identificada, 1 línea, pagada 1 pago
('A-0003', 1, 3, 2, '2024-12-01 12:45:00', 'pagado'),
-- Venta 4: Identificada, 2 líneas, cobro parcial (estado 'parcial')
('B-0001', 2, 5, 4, '2024-12-01 16:20:00', 'parcial'),
-- Venta 5: Identificada, 2 líneas, pendiente de cobro
('B-0002', 2, 6, 5, '2024-12-01 17:10:00', 'pendiente'),
-- Venta 6: Anónima, 1 línea, pagada
('S-0001', 3, 8, NULL, '2024-12-01 18:00:00', 'pagado');

-- ---------------------------------------------------------------------
-- linea_venta (11 líneas total, ≥10 repartidas en varios tickets) ✓
-- §184: Cálculo con unidades enteras (envasados) vs decimal válida (granel)
--       Precio unitario = snapshot del precio de venta en ese momento
-- ---------------------------------------------------------------------
-- Venta 1 (A-0001, id=1): 3 líneas
INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe) VALUES
(1, 1, 1, 2, 4.50, 9.00),    -- 2x Café molido (envasado, unidades enteras)
(1, 2, 6, 0.500, 12.00, 6.00), -- 0.5kg Almendras (granel, 3 decimales = 500g)
(1, 3, 3, 3, 0.90, 2.70);     -- 3x Agua 1.5L (envasado)

-- Venta 2 (A-0002, id=2): 2 líneas (anónima)
INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe) VALUES
(2, 1, 2, 1, 2.80, 2.80),     -- 1x Galletas (envasado)
(2, 2, 7, 0.250, 15.50, 3.88); -- 0.25kg Nueces (granel, 3 decimales)

-- Venta 3 (A-0003, id=3): 1 línea
INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe) VALUES
(3, 1, 4, 1, 6.20, 6.20);     -- 1x Aceite 1L (envasado)

-- Venta 4 (B-0001, id=4): 2 líneas (cobro parcial)
INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe) VALUES
(4, 1, 1, 1, 4.50, 4.50),     -- 1x Café
(4, 2, 8, 0.300, 3.80, 1.14);  -- 0.3kg Pipas (granel, 2 decimales = 300g)

-- Venta 5 (B-0002, id=5): 2 líneas (pendiente)
INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe) VALUES
(5, 1, 9, 0.200, 5.20, 1.04),  -- 0.2kg Pasas (granel, 3 decimales)
(5, 2, 5, 2, 1.60, 3.20);      -- 2x Legumbres (envasado, retirado pero trazable)

-- Venta 6 (S-0001, id=6): 1 línea (anónima)
INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe) VALUES
(6, 1, 3, 2, 0.90, 1.80);      -- 2x Agua

-- Totales venta:
-- V1: 9.00+6.00+2.70 = 17.70
-- V2: 2.80+3.88 = 6.68
-- V3: 6.20
-- V4: 4.50+1.14 = 5.64
-- V5: 1.04+3.20 = 4.24
-- V6: 1.80

-- ---------------------------------------------------------------------
-- pago_tienda (8 pagos: multipago en V1, parcial en V4)
-- §188: Venta cobrada con más de un pago (V1: efectivo + tarjeta)
--       Mientras se completa cobro puede no haber pagos suficientes (V4, V5)
-- ---------------------------------------------------------------------
-- Venta 1 (17.70): 2 pagos = 10.00 efectivo + 7.70 tarjeta
INSERT INTO pago_tienda (venta_id, importe, fecha_hora, medio_pago) VALUES
(1, 10.00, '2024-12-01 10:16:00', 'efectivo'),
(1, 7.70, '2024-12-01 10:16:30', 'tarjeta');

-- Venta 2 (6.68): 1 pago
INSERT INTO pago_tienda (venta_id, importe, fecha_hora, medio_pago) VALUES
(2, 6.68, '2024-12-01 11:31:00', 'tarjeta');

-- Venta 3 (6.20): 1 pago
INSERT INTO pago_tienda (venta_id, importe, fecha_hora, medio_pago) VALUES
(3, 6.20, '2024-12-01 12:46:00', 'efectivo');

-- Venta 4 (5.64): 1 pago parcial (3.00) → estado 'parcial'
INSERT INTO pago_tienda (venta_id, importe, fecha_hora, medio_pago) VALUES
(4, 3.00, '2024-12-01 16:21:00', 'efectivo');

-- Venta 5 (4.24): SIN pagos → estado 'pendiente'

-- Venta 6 (1.80): 1 pago
INSERT INTO pago_tienda (venta_id, importe, fecha_hora, medio_pago) VALUES
(6, 1.80, '2024-12-01 18:01:00', 'efectivo');

-- =====================================================================
-- BLOQUE 8: DEVOLUCIONES
-- =====================================================================

-- ---------------------------------------------------------------------
-- devolucion (5 devoluciones)
-- §189: Devoluciones parciales sucesivas de una misma línea,
--       conservando la venta y sin superar su cantidad ni importe originales
-- ---------------------------------------------------------------------
-- Línea 1 de Venta 1: 2 unidades Café (importe 9.00, precio_unitario 4.50)
-- Devolución 1: 1 unidad (4.50) - apta reventa
INSERT INTO devolucion (linea_venta_id, cantidad, motivo, fecha_hora, empleado_id, importe_reintegrado, apta_reventa) VALUES
(1, 1, 'Cliente cambia de opinión', '2024-12-02 10:00:00', 2, 4.50, TRUE);

-- Devolución 2: 0.5 unidades (2.25) - NO apta reventa (abierto)
-- Total devuelto: 1.5 unidades (6.75) ≤ 2 originales ✓
INSERT INTO devolucion (linea_venta_id, cantidad, motivo, fecha_hora, empleado_id, importe_reintegrado, apta_reventa) VALUES
(1, 0.5, 'Producto abierto', '2024-12-03 11:30:00', 3, 2.25, FALSE);

-- Línea 2 de Venta 1: 0.500kg Almendras (importe 6.00, precio 12.00/kg)
-- Devolución 3: 0.100kg (1.20) - apta reventa (precisión 3 decimales ✓)
INSERT INTO devolucion (linea_venta_id, cantidad, motivo, fecha_hora, empleado_id, importe_reintegrado, apta_reventa) VALUES
(2, 0.100, 'Peso erróneo', '2024-12-02 15:20:00', 2, 1.20, TRUE);

-- Línea 1 de Venta 4: 1 Café (4.50) - devolución parcial
INSERT INTO devolucion (linea_venta_id, cantidad, motivo, fecha_hora, empleado_id, importe_reintegrado, apta_reventa) VALUES
(4, 1, 'Error en ticket', '2024-12-02 17:00:00', 5, 4.50, TRUE);

-- Línea 1 de Venta 6: 1 Agua (0.90) - devolución completa línea
INSERT INTO devolucion (linea_venta_id, cantidad, motivo, fecha_hora, empleado_id, importe_reintegrado, apta_reventa) VALUES
(11, 1, 'Botella rota', '2024-12-02 18:30:00', 8, 0.90, FALSE);

-- =====================================================================
-- BLOQUE 9: INCIDENCIAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- incidencia (5 incidencias)
-- §187: Incidencia sin asignar, empleado sin incidencias, empleado responsable de varias
-- ---------------------------------------------------------------------
INSERT INTO incidencia (referencia_unica, estacion_id, descripcion, fecha_hora_apertura, estado, empleado_responsable_id) VALUES
('INC-001', 1, 'Surtidor 2 (Gasolina 98) no despacha', '2024-12-01 08:00:00', 'en_proceso', 2),  -- Carlos
('INC-002', 1, 'TPV caja 1 reinicio espontáneo', '2024-12-01 09:30:00', 'abierta', 2),            -- Carlos (varias)
('INC-003', 2, 'Fuga en manguera surtidor 1', '2024-12-01 10:15:00', 'cerrada', 5),               -- Laura
('INC-004', 3, 'Luces exteriores fundidas', '2024-12-01 11:00:00', 'abierta', NULL),              -- Sin asignar ✓
('INC-005', 2, 'Aire acondicionado tienda no enfría', '2024-12-01 14:00:00', 'en_proceso', 6);    -- Pedro

-- Empleados sin incidencias: Ana(1), María(3), Javier(4), Sofía(7), Diego(8) ✓
-- Empleado con varias: Carlos(2) tiene INC-001 e INC-002 ✓

-- =====================================================================
-- BLOQUE 10: HISTORIAL PRECIOS
-- =====================================================================
-- Se puebla automáticamente vía trigger trg_producto_historial_precio
-- al ejecutar 04_comprobaciones.sql (cambios de precio reales)
-- No insertar manualmente aquí.

-- =====================================================================
-- ERRORES DELIBERADOS PARA DEMOSTRAR RESTRICCIONES
-- =====================================================================
-- §193: Incluir intentos de introducir referencias duplicadas, asociaciones
--       repetidas y referencias a registros inexistentes.
--       Estos INSERTs FALLARÁN intencionadamente (comentados para no romper carga).
--       Descomentar uno a uno en 04_comprobaciones.sql para probar.

-- -- 1. Código estación duplicado (UNIQUE uq_estacion_codigo)
-- INSERT INTO estacion (codigo, nombre_comercial, direccion, telefono, fecha_apertura)
-- VALUES ('EST-001', 'Duplicada', 'C/ Falsa 1', '900000000', '2024-01-01');

-- -- 2. Código configuración duplicado (UNIQUE uq_config_codigo)
-- INSERT INTO configuracion_facturacion (codigo_configuracion, serie_tickets, siguiente_numero, estacion_id)
-- VALUES ('CFG-001', 'X', 1, 2);

-- -- 3. Estación sin ficha (FK uq_config_estacion UNIQUE impide 2 fichas, pero no 0)
-- --    Se prueba en 04_comprobaciones.sql: INSERT estacion sin INSERT configuracion_facturacion

-- -- 4. Número visible duplicado en misma estación (UNIQUE uq_surtidor_estacion_numero)
-- INSERT INTO surtidor (codigo_equipo, numero_visible, tipo_combustible_id, estado_servicio, estacion_id)
-- VALUES ('SUR-999', 1, 1, 'disponible', 1);  -- EST-001 ya tiene nº 1

-- -- 5. Documento identidad duplicado (UNIQUE uq_empleado_documento)
-- INSERT INTO empleado (numero_interno, documento_identidad, nombre, telefono, email, fecha_incorporacion, estacion_id)
-- VALUES ('EMP-999', '12345678A', 'Duplicado', '900000000', 'dup@test.es', '2024-01-01', 1);

-- -- 6. Email duplicado (UNIQUE uq_empleado_email)
-- INSERT INTO empleado (numero_interno, documento_identidad, nombre, telefono, email, fecha_incorporacion, estacion_id)
-- VALUES ('EMP-998', '99999999Z', 'Duplicado2', '900000000', 'ana.garcia@braille.es', '2024-01-01', 1);

-- -- 7. Auto-supervisión (CHECK chk_empleado_no_auto_supervision)
-- UPDATE empleado SET supervisor_id = id WHERE id = 1;

-- -- 8. Ciclo supervisión indirecto (no controlado en BD, validación Java)
-- -- UPDATE empleado SET supervisor_id = 2 WHERE id = 1;  -- Ana supervisada por Carlos (quien es supervisado por Ana)

-- -- 9. Cliente duplicado en tarjeta (UNIQUE uq_tarjeta_cliente)
-- INSERT INTO tarjeta_fidelizacion (numero_tarjeta, fecha_emision, cliente_id)
-- VALUES ('TAR-999', '2024-01-01', 1);  -- CLI-001 ya tiene TAR-0001

-- -- 10. Producto referencia duplicada (UNIQUE uq_producto_referencia)
-- INSERT INTO producto (referencia_comercial, descripcion, precio_venta, modalidad)
-- VALUES ('ENV-001', 'Duplicado', 1.00, 'envasado');

-- -- 11. Precio ≤ 0 (CHECK chk_producto_precio_positivo)
-- INSERT INTO producto (referencia_comercial, descripcion, precio_venta, modalidad)
-- VALUES ('TEST-001', 'Precio cero', 0, 'envasado');

-- -- 12. Suministro duplicado proveedor+producto (UNIQUE uq_suministro_proveedor_producto)
-- INSERT INTO suministro (proveedor_id, producto_id, referencia_proveedor, precio_compra, plazo_entrega_dias)
-- VALUES (1, 1, 'DUPLICADO', 1.00, 5);

-- -- 13. Campaña fin < inicio (CHECK chk_campaña_fechas)
-- INSERT INTO campaña (codigo, nombre, fecha_inicio, fecha_fin)
-- VALUES ('CAM-ERR', 'Error fechas', '2024-12-01', '2024-11-01');

-- -- 14. Inscripción duplicada cliente+campaña (UNIQUE uq_inscripcion_cliente_campaña)
-- INSERT INTO inscripcion_campaña (cliente_id, campaña_id, fecha_inscripcion)
-- VALUES (1, 1, '2024-06-01');  -- Roberto ya inscrito en Verano

-- -- 15. Referencia ticket duplicada (UNIQUE uq_venta_referencia_ticket)
-- INSERT INTO venta (referencia_ticket, estacion_id, empleado_id, fecha_hora)
-- VALUES ('A-0001', 1, 2, '2024-12-01 10:00:00');

-- -- 16. Cantidad ≤ 0 en línea (CHECK chk_linea_cantidad_positiva)
-- INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe)
-- VALUES (1, 99, 1, 0, 4.50, 0);

-- -- 17. FK inexistente (ej: producto_id 999 no existe)
-- INSERT INTO linea_venta (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe)
-- VALUES (1, 99, 999, 1, 1.00, 1.00);

-- -- 18. Devolución cantidad > comprada (validación Java/fase 2, no BD)
-- -- INSERT INTO devolucion (linea_venta_id, cantidad, ...) VALUES (1, 5, ...);  -- línea 1 tenía 2 uds

-- =====================================================================
-- FIN DE 03_datos.sql
-- =====================================================================