-- =====================================================================
-- 01_esquema.sql
-- Ampliación de la aplicación de gasolinera con MySQL - Fase 1
-- Acceso a Datos - 2.º DAM
--
-- ESTADO: COMPLETO (Bloques 1–10).
--   Bloque 1: estaciones, ficha de facturación, tipos de combustible, surtidores.
--   Bloque 2: empleados, tipos de función, asignaciones de función (periodos),
--             4 tablas específicas de función, supervisión.
--   Bloque 3: clientes y tarjetas de fidelización.
--   Bloque 4: productos (envasados y a granel).
--   Bloque 5: proveedores y acuerdos de suministro.
--   Bloque 6: campañas promocionales e inscripciones.
--   Bloque 7: ventas, líneas de venta y pagos de tienda.
--   Bloque 8: devoluciones.
--   Bloque 9: incidencias de trabajo.
--   Bloque 10: historial de precios (trigger en 02_triggers.sql).
--
-- ORDEN DE EJECUCIÓN DE LOS SCRIPTS:
--   01_esquema.sql -> 02_triggers.sql -> 03_datos.sql
--   (04_comprobaciones.sql se ejecuta aparte, después de los tres anteriores)
--
-- NOTAS IMPORTANTES:
--  * Motor InnoDB en todas las tablas (necesario para claves foráneas y transacciones).
--  * Todas las tablas tienen como clave primaria un único entero autoincremental.
--  * Las referencias de negocio (codigo, codigo_equipo, numero_tarjeta, referencia_ticket...)
--    se mantienen únicas con UNIQUE, pero no son clave primaria.
--  * Tipos de columna: textos VARCHAR (teléfono también, para conservar prefijo y espacios),
--    fechas DATE, datetimes DATETIME, números enteros sin signo, decimales para dinero/cantidades.
--  * Claves foráneas con ON DELETE RESTRICT y ON UPDATE RESTRICT: MySQL rechaza borrar
--    o cambiar el id de algo que tiene datos relacionados, para conservar el rastro.
--  * Nombre de la base de datos: gasolinera.
--  * Las tablas se crean en orden: primero las que no apuntan a ninguna otra,
--    después las que apuntan a ellas.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS gasolinera
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE gasolinera;

-- =====================================================================
-- BLOQUE 1: ESTACIONES Y SURTIDORES
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 1: estacion
-- Origen: "De cada una necesita conocer su código interno, que no se repite
-- en la empresa, su nombre comercial, dirección, teléfono y fecha de apertura."
-- Todas las columnas obligatorias (la empresa "necesita conocer" todos esos datos).
-- ---------------------------------------------------------------------
CREATE TABLE estacion (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo           VARCHAR(20)  NOT NULL,
  nombre_comercial VARCHAR(100) NOT NULL,
  direccion        VARCHAR(200) NOT NULL,
  telefono         VARCHAR(20)  NOT NULL,
  fecha_apertura   DATE         NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_estacion_codigo UNIQUE (codigo)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 2: tipo_combustible
-- Tabla catálogo (no sale del enunciado) para permitir añadir combustibles
-- nuevos (gas, eléctrico...) sin ALTER TABLE.
-- ---------------------------------------------------------------------
CREATE TABLE tipo_combustible (
  id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50)  NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_tipo_combustible_nombre UNIQUE (nombre)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 3: configuracion_facturacion (la "ficha" de cada estación)
-- Origen: "Cada estación dispone de una ficha propia de configuración de
-- facturación, con un código de configuración único, la serie de sus tickets,
-- el siguiente número que debe utilizar y el texto que aparece al pie de los
-- justificantes."
-- Regla: "Una estación debe tener exactamente una ficha y una ficha solo
-- puede corresponder a una estación."
--  - estacion_id FK obligatoria y UNIQUE: no hay fichas sin estación y una
--    estación no puede tener dos fichas.
--  - texto_pie opcional (el enunciado no dice que sea obligatorio).
-- LIMITACIÓN: la BD no impide estación sin ficha. Fase 2: transacción conjunta.
-- ---------------------------------------------------------------------
CREATE TABLE configuracion_facturacion (
  id                   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo_configuracion VARCHAR(20)  NOT NULL,
  serie_tickets        VARCHAR(20)  NOT NULL,
  siguiente_numero     INT UNSIGNED NOT NULL DEFAULT 1,
  texto_pie            VARCHAR(255) NULL,
  estacion_id          INT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_config_codigo  UNIQUE (codigo_configuracion),
  CONSTRAINT uq_config_estacion UNIQUE (estacion_id),
  CONSTRAINT fk_config_estacion FOREIGN KEY (estacion_id)
    REFERENCES estacion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 4: surtidor
-- Origen: "De cada surtidor se conserva un código de equipo único en toda
-- la empresa, su número visible dentro de la estación, el tipo de combustible
-- dispensado y su estado de servicio."
-- Reglas:
--  - Un surtidor pertenece siempre a una única estación (estacion_id obligatoria).
--  - Dos surtidores de una misma estación no pueden tener el mismo número
--    visible (UNIQUE compuesto estacion_id + numero_visible).
--  - Estado de servicio: ENUM con 3 valores. Default 'no disponible' (alta sin habilitar).
--  - tipo_combustible_id FK obligatoria.
-- LIMITACIÓN: BD no impide "al menos un surtidor" ni "no retirar el último".
-- Fase 2: trigger o lógica de aplicación.
-- ---------------------------------------------------------------------
CREATE TABLE surtidor (
  id                  INT UNSIGNED      NOT NULL AUTO_INCREMENT,
  codigo_equipo       VARCHAR(20)       NOT NULL,
  numero_visible      SMALLINT UNSIGNED NOT NULL,
  tipo_combustible_id INT UNSIGNED      NOT NULL,
  estado_servicio     ENUM('disponible', 'no disponible', 'averiado')
                      NOT NULL DEFAULT 'no disponible',
  estacion_id         INT UNSIGNED      NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_surtidor_codigo_equipo UNIQUE (codigo_equipo),
  CONSTRAINT uq_surtidor_estacion_numero UNIQUE (estacion_id, numero_visible),
  CONSTRAINT fk_surtidor_estacion FOREIGN KEY (estacion_id)
    REFERENCES estacion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_surtidor_tipo_combustible FOREIGN KEY (tipo_combustible_id)
    REFERENCES tipo_combustible (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 2: PERSONAL
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 5: empleado
-- Origen: "Cada empleado tiene un número interno único, documento de
-- identidad, nombre, datos de contacto y fecha de incorporación.
-- En esta versión trabaja adscrito a una única estación, que puede tener
-- varios empleados."
-- Decisiones:
--  - numero_interno UNIQUE (lo dice el texto).
--  - documento_identidad UNIQUE: una persona no figura dos veces (deducción).
--  - email UNIQUE (correo individual); telefono NO único (puede ser fijo compartido).
--  - estacion_id obligatoria, sin UNIQUE.
--  - supervisor_id FK autoreferente NULLABLE (un empleado puede no tener
--    supervisor o tener uno solo). CHECK supervisor_id <> id evita auto-supervisión
--    directa. Ciclos indirectos (A→B→C→A) se validan en Java/fase 2.
--  - Fase 1: solo responsable actual, no historial de supervisión.
-- ---------------------------------------------------------------------
CREATE TABLE empleado (
  id                  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numero_interno      VARCHAR(20)  NOT NULL,
  documento_identidad VARCHAR(20)  NOT NULL,
  nombre              VARCHAR(100) NOT NULL,
  telefono            VARCHAR(20)  NOT NULL,
  email               VARCHAR(100) NOT NULL,
  fecha_incorporacion DATE         NOT NULL,
  estacion_id         INT UNSIGNED NOT NULL,
  supervisor_id       INT UNSIGNED NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_empleado_numero_interno UNIQUE (numero_interno),
  CONSTRAINT uq_empleado_documento UNIQUE (documento_identidad),
  CONSTRAINT uq_empleado_email UNIQUE (email),
  CONSTRAINT fk_empleado_estacion FOREIGN KEY (estacion_id)
    REFERENCES estacion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_empleado_supervisor FOREIGN KEY (supervisor_id)
    REFERENCES empleado (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT chk_empleado_no_auto_supervision CHECK (supervisor_id <> id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 6: tipo_funcion
-- Catálogo de funciones (cajero, expendedor, responsable_tienda, jefe_estacion).
-- Tabla aparte porque "la empresa prevé añadir otras funciones en el futuro,
-- con información específica propia". Una función nueva seguirá necesitando
-- su propia tabla específica.
-- ---------------------------------------------------------------------
CREATE TABLE tipo_funcion (
  id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50)  NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_tipo_funcion_nombre UNIQUE (nombre)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 7: asignacion_funcion (un periodo de una función por fila)
-- Origen: "Estas funciones se asignan y retiran de manera independiente.
-- De cada periodo deben conservarse la fecha de inicio, la fecha de fin
-- cuando termine y las condiciones específicas que tuvo esa asignación."
-- y "El historial anterior debe permanecer intacto".
--  - Una fila = un periodo. No se borran filas.
--  - fecha_fin NULL = sigue en la función.
--  - empleado_id sin UNIQUE: una persona tiene varios periodos.
--  - tipo_funcion_id se guarda aquí (duplicado a propósito para verlo de un vistazo).
--  - NO hay UNIQUE parcial (empleado_id, tipo_funcion_id, fecha_inicio):
--    decisión B (§6.1) — los solapes reales requieren comparar rangos de fechas,
--    validación en Java/fase 2 (trigger o lógica de aplicación).
-- LIMITACIONES (fase 2): BD no impide periodos solapados misma función misma
-- persona, ni que tipo_funcion_id no coincida con la tabla específica del periodo.
-- ---------------------------------------------------------------------
CREATE TABLE asignacion_funcion (
  id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  empleado_id     INT UNSIGNED NOT NULL,
  tipo_funcion_id INT UNSIGNED NOT NULL,
  fecha_inicio    DATE         NOT NULL,
  fecha_fin       DATE         NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_asignacion_empleado FOREIGN KEY (empleado_id)
    REFERENCES empleado (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_asignacion_tipo_funcion FOREIGN KEY (tipo_funcion_id)
    REFERENCES tipo_funcion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 8: funcion_cajero
-- Condiciones específicas del periodo de función "cajero".
--  - limite_devoluciones: importe máximo autorizado para devoluciones (DECIMAL UNSIGNED).
--  - FK UNIQUE a asignacion_funcion.id: un solo conjunto de condiciones por periodo.
-- ---------------------------------------------------------------------
CREATE TABLE funcion_cajero (
  id                    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  asignacion_funcion_id INT UNSIGNED NOT NULL,
  limite_devoluciones   DECIMAL(10,2) UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_funcion_cajero_asignacion UNIQUE (asignacion_funcion_id),
  CONSTRAINT fk_funcion_cajero_asignacion FOREIGN KEY (asignacion_funcion_id)
    REFERENCES asignacion_funcion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 9: funcion_expendedor
-- Condiciones específicas del periodo de función "expendedor".
--  - numero_acreditacion: número de la acreditación para manipular combustibles.
--  - caducidad_acreditacion: fecha de caducidad de la acreditación.
--  - FK UNIQUE a asignacion_funcion.id.
-- ---------------------------------------------------------------------
CREATE TABLE funcion_expendedor (
  id                    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  asignacion_funcion_id INT UNSIGNED NOT NULL,
  numero_acreditacion   VARCHAR(50)  NOT NULL,
  caducidad_acreditacion DATE        NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_funcion_expendedor_asignacion UNIQUE (asignacion_funcion_id),
  CONSTRAINT fk_funcion_expendedor_asignacion FOREIGN KEY (asignacion_funcion_id)
    REFERENCES asignacion_funcion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 10: funcion_responsable_tienda
-- Condiciones específicas del periodo de función "responsable_tienda".
--  - presupuesto_compras: presupuesto autorizado de compras (DECIMAL UNSIGNED).
--  - FK UNIQUE a asignacion_funcion.id.
-- ---------------------------------------------------------------------
CREATE TABLE funcion_responsable_tienda (
  id                    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  asignacion_funcion_id INT UNSIGNED NOT NULL,
  presupuesto_compras   DECIMAL(12,2) UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_funcion_resp_tienda_asignacion UNIQUE (asignacion_funcion_id),
  CONSTRAINT fk_funcion_resp_tienda_asignacion FOREIGN KEY (asignacion_funcion_id)
    REFERENCES asignacion_funcion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 11: funcion_jefe_estacion
-- Condiciones específicas del periodo de función "jefe_estacion".
--  - nivel_autorizacion: nivel para operaciones excepcionales.
--    Decisión §6.2 — opción B: VARCHAR(20) con valores 'basico', 'avanzado', 'total'.
--    Legible, extensible sin migración. Orden requiere CASE en consultas.
--  - FK UNIQUE a asignacion_funcion.id.
-- ---------------------------------------------------------------------
CREATE TABLE funcion_jefe_estacion (
  id                    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  asignacion_funcion_id INT UNSIGNED NOT NULL,
  nivel_autorizacion    VARCHAR(20)  NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_funcion_jefe_asignacion UNIQUE (asignacion_funcion_id),
  CONSTRAINT fk_funcion_jefe_asignacion FOREIGN KEY (asignacion_funcion_id)
    REFERENCES asignacion_funcion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT chk_jefe_nivel_valido CHECK (nivel_autorizacion IN ('basico','avanzado','total'))
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 3: CLIENTES Y TARJETAS DE FIDELIZACIÓN
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 12: cliente
-- Origen: "De los clientes registrados se guarda un código único, nombre
-- y datos de contacto. No es obligatorio facilitar todos los medios de contacto."
--  - codigo UNIQUE (referencia de negocio).
--  - telefono y email NULLABLE (no obligatorios).
--  - PK autoincremental id.
-- ---------------------------------------------------------------------
CREATE TABLE cliente (
  id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo    VARCHAR(20)  NOT NULL,
  nombre    VARCHAR(100) NOT NULL,
  telefono  VARCHAR(20)  NULL,
  email     VARCHAR(100) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_cliente_codigo UNIQUE (codigo)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 13: tarjeta_fidelizacion
-- Origen: "La empresa dispone de tarjetas de fidelización identificadas
-- por un número único. Puede recibir un lote y registrarlo antes de
-- entregarlas: esas tarjetas permanecen sin titular."
--  - numero_tarjeta UNIQUE (referencia de negocio).
--  - fecha_emision obligatoria.
--  - cliente_id FK NULLABLE (tarjeta sin asignar). UNIQUE en cliente_id:
--    "un cliente puede no tener tarjeta o tener una sola" y
--    "no se asignan dos simultáneamente a una misma persona".
--  - fecha_asignacion NULLABLE (cuando se entrega al cliente).
-- ---------------------------------------------------------------------
CREATE TABLE tarjeta_fidelizacion (
  id                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numero_tarjeta    VARCHAR(30)  NOT NULL,
  fecha_emision     DATE         NOT NULL,
  cliente_id        INT UNSIGNED NULL,
  fecha_asignacion  DATE         NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_tarjeta_numero UNIQUE (numero_tarjeta),
  CONSTRAINT uq_tarjeta_cliente UNIQUE (cliente_id),
  CONSTRAINT fk_tarjeta_cliente FOREIGN KEY (cliente_id)
    REFERENCES cliente (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 4: PRODUCTOS (ENVASADOS Y A GRANEL)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 14: producto
-- Origen: "Cada producto del catálogo tiene una referencia comercial única,
-- descripción, precio de venta vigente y estado de comercialización.
-- Los productos retirados deben seguir siendo identificables en las
-- operaciones antiguas."
--  - Modalidad ENUM: 'envasado' o 'granel'. "Cada producto pertenece a una
--    única modalidad y la mantiene durante toda su comercialización."
--  - precio_venta DECIMAL > 0 (CHECK).
--  - estado_comercializacion: 'activo' | 'retirado' (productos retirados
--    siguen en BD para trazabilidad).
-- ---------------------------------------------------------------------
CREATE TABLE producto (
  id                       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  referencia_comercial     VARCHAR(30)  NOT NULL,
  descripcion              VARCHAR(200) NOT NULL,
  precio_venta             DECIMAL(10,2) UNSIGNED NOT NULL,
  modalidad                ENUM('envasado','granel') NOT NULL,
  estado_comercializacion  ENUM('activo','retirado') NOT NULL DEFAULT 'activo',
  PRIMARY KEY (id),
  CONSTRAINT uq_producto_referencia UNIQUE (referencia_comercial),
  CONSTRAINT chk_producto_precio_positivo CHECK (precio_venta > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 15: producto_envasado
-- Información específica de productos envasados: "se indica el formato
-- del envase". "La cantidad comprada es un número entero positivo de unidades."
--  - FK UNIQUE a producto.id (herencia 1:1 por modalidad).
--  - formato_envase: descripción del formato (ej: 'bolsa 1kg', 'pack 6ud').
-- ---------------------------------------------------------------------
CREATE TABLE producto_envasado (
  id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  producto_id     INT UNSIGNED NOT NULL,
  formato_envase  VARCHAR(50)  NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_producto_envasado_producto UNIQUE (producto_id),
  CONSTRAINT fk_producto_envasado_producto FOREIGN KEY (producto_id)
    REFERENCES producto (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 16: producto_granel
-- Información específica de productos a granel: "se conserva la precisión
-- de pesada admitida". "La cantidad puede ser decimal y debe respetar la
-- precisión de pesada admitida por el producto."
--  - FK UNIQUE a producto.id.
--  - precision_pesada: número de decimales permitidos (ej: 3 = 0.001 kg).
--    Se usa en Java para validar que la cantidad tiene como máximo esos decimales.
-- ---------------------------------------------------------------------
CREATE TABLE producto_granel (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  producto_id      INT UNSIGNED NOT NULL,
  precision_pesada TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_producto_granel_producto UNIQUE (producto_id),
  CONSTRAINT fk_producto_granel_producto FOREIGN KEY (producto_id)
    REFERENCES producto (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 5: PROVEEDORES Y SUMINISTRO
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 17: proveedor
-- Origen: "De los proveedores se guarda un código interno único, identificación
-- fiscal, razón social y datos de contacto. El catálogo incluye exclusivamente
-- proveedores con los que ya existe algún acuerdo de suministro."
--  - codigo_interno UNIQUE, identificacion_fiscal UNIQUE.
--  - telefono, email NULLABLE (datos de contacto no obligatorios).
--  - Regla "al menos un producto" y "no eliminar último acuerdo" -> fase 2.
-- ---------------------------------------------------------------------
CREATE TABLE proveedor (
  id                    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo_interno        VARCHAR(20)  NOT NULL,
  identificacion_fiscal VARCHAR(20)  NOT NULL,
  razon_social          VARCHAR(150) NOT NULL,
  telefono              VARCHAR(20)  NULL,
  email                 VARCHAR(100) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_proveedor_codigo UNIQUE (codigo_interno),
  CONSTRAINT uq_proveedor_nif UNIQUE (identificacion_fiscal)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 18: suministro
-- Origen: "Un proveedor puede suministrar varios productos y un producto
-- puede comprarse a varios proveedores. Para cada acuerdo interesa conocer
-- la referencia que utiliza ese proveedor, el precio de compra acordado y
-- el plazo habitual de entrega. No se duplicará el mismo acuerdo vigente
-- entre un proveedor y un producto."
--  - proveedor_id + producto_id UNIQUE compuesto (evita duplicado vigente).
--  - referencia_proveedor: código que usa el proveedor para ese producto.
--  - precio_compra DECIMAL > 0.
--  - plazo_entrega_dias: entero >= 0.
--  - Regla "todo proveedor ≥1 producto, todo producto ≥1 proveedor" -> fase 2.
-- ---------------------------------------------------------------------
CREATE TABLE suministro (
  id                   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  proveedor_id         INT UNSIGNED NOT NULL,
  producto_id          INT UNSIGNED NOT NULL,
  referencia_proveedor VARCHAR(50)  NOT NULL,
  precio_compra        DECIMAL(10,2) UNSIGNED NOT NULL,
  plazo_entrega_dias   SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  CONSTRAINT uq_suministro_proveedor_producto UNIQUE (proveedor_id, producto_id),
  CONSTRAINT fk_suministro_proveedor FOREIGN KEY (proveedor_id)
    REFERENCES proveedor (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_suministro_producto FOREIGN KEY (producto_id)
    REFERENCES producto (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT chk_suministro_precio_positivo CHECK (precio_compra > 0)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 6: CAMPAÑAS PROMOCIONALES
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 19: campaña
-- Origen: "La empresa prepara campañas con un código único, nombre,
-- descripción y fechas de inicio y fin. La fecha de fin no puede ser
-- anterior a la de inicio. Puede registrarlas antes de que se apunte
-- ningún cliente, y un cliente puede no participar en ninguna."
--  - codigo UNIQUE, fechas inicio/fin, CHECK fin >= inicio.
-- ---------------------------------------------------------------------
CREATE TABLE campaña (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo       VARCHAR(20)  NOT NULL,
  nombre       VARCHAR(100) NOT NULL,
  descripcion  VARCHAR(500) NULL,
  fecha_inicio DATE         NOT NULL,
  fecha_fin    DATE         NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_campaña_codigo UNIQUE (codigo),
  CONSTRAINT chk_campaña_fechas CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 20: inscripcion_campaña
-- Origen: "Un cliente puede inscribirse en varias campañas y cada campaña
-- puede tener numerosos inscritos. Se conserva la fecha de cada inscripción
-- y no se permite inscribir dos veces al mismo cliente en la misma campaña.
-- La participación requiere que el cliente esté registrado, pero no que tenga tarjeta."
--  - cliente_id + campaña_id UNIQUE compuesto (evita duplicado).
--  - fecha_inscripcion obligatoria.
-- ---------------------------------------------------------------------
CREATE TABLE inscripcion_campaña (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  cliente_id   INT UNSIGNED NOT NULL,
  campaña_id   INT UNSIGNED NOT NULL,
  fecha_inscripcion DATE      NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_inscripcion_cliente_campaña UNIQUE (cliente_id, campaña_id),
  CONSTRAINT fk_inscripcion_cliente FOREIGN KEY (cliente_id)
    REFERENCES cliente (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_inscripcion_campaña FOREIGN KEY (campaña_id)
    REFERENCES campaña (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 7: VENTAS Y PAGOS DE TIENDA
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 21: venta
-- Origen: "Cada venta de tienda se realiza en una única estación y la
-- registra un empleado. Tiene una referencia de ticket única en la empresa,
-- fecha y hora, y puede estar asociada a un cliente registrado. Las compras
-- anónimas también deben poder guardarse."
--  - referencia_ticket UNIQUE global (formato: serie + '-' + número, VARCHAR(31)).
--    Decisión §6.5 opción A: serie (≤20) + '-' + número (≤10).
--  - estacion_id, empleado_id obligatorios. cliente_id NULLABLE (compra anónima).
--  - estado_cobro ENUM: 'pendiente', 'parcial', 'pagado'.
--    Permite distinguir estados mientras se completa el cobro.
-- ---------------------------------------------------------------------
CREATE TABLE venta (
  id                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  referencia_ticket VARCHAR(31)  NOT NULL,
  estacion_id       INT UNSIGNED NOT NULL,
  empleado_id       INT UNSIGNED NOT NULL,
  cliente_id        INT UNSIGNED NULL,
  fecha_hora        DATETIME     NOT NULL,
  estado_cobro      ENUM('pendiente','parcial','pagado') NOT NULL DEFAULT 'pendiente',
  PRIMARY KEY (id),
  CONSTRAINT uq_venta_referencia_ticket UNIQUE (referencia_ticket),
  CONSTRAINT fk_venta_estacion FOREIGN KEY (estacion_id)
    REFERENCES estacion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_venta_empleado FOREIGN KEY (empleado_id)
    REFERENCES empleado (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_venta_cliente FOREIGN KEY (cliente_id)
    REFERENCES cliente (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 22: linea_venta
-- Origen: "Una venta registrada contiene al menos una línea. Cada línea
-- pertenece a una sola venta y corresponde a un producto del catálogo.
-- Dentro de un ticket, las líneas tienen un número de orden que no se repite.
-- Cada línea conserva la cantidad vendida, el precio unitario realmente
-- aplicado y el importe resultante. El precio del catálogo puede cambiar
-- después: esos cambios no deben recalcular ni modificar tickets anteriores."
--  - venta_id + numero_orden UNIQUE compuesto.
--  - cantidad: DECIMAL (entera para envasado, decimal para granel).
--    Validación de cantidad según modalidad -> Java (fase 1 demo).
--  - precio_unitario: precio realmente cobrado (snapshot, no cambia).
--  - importe = cantidad * precio_unitario (guardado, no calculado en BD).
-- ---------------------------------------------------------------------
CREATE TABLE linea_venta (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  venta_id         INT UNSIGNED NOT NULL,
  numero_orden     SMALLINT UNSIGNED NOT NULL,
  producto_id      INT UNSIGNED NOT NULL,
  cantidad         DECIMAL(10,3) UNSIGNED NOT NULL,
  precio_unitario  DECIMAL(10,2) UNSIGNED NOT NULL,
  importe          DECIMAL(10,2) UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_linea_venta_orden UNIQUE (venta_id, numero_orden),
  CONSTRAINT fk_linea_venta_venta FOREIGN KEY (venta_id)
    REFERENCES venta (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_linea_venta_producto FOREIGN KEY (producto_id)
    REFERENCES producto (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT chk_linea_cantidad_positiva CHECK (cantidad > 0),
  CONSTRAINT chk_linea_precio_positivo CHECK (precio_unitario > 0),
  CONSTRAINT chk_linea_importe_positivo CHECK (importe > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 23: pago_tienda
-- Origen: "La información de cobro se integrará con Pagos. Un cobro de
-- tienda corresponde a una única venta y una venta puede cobrarse mediante
-- uno o varios pagos, por ejemplo parte en efectivo y parte con tarjeta.
-- Se necesita conocer importe, fecha y hora, y medio de pago. Mientras se
-- completa el cobro puede no haber todavía pagos suficientes; al confirmar
-- que la venta está pagada, la suma debe coincidir con su importe."
--  - venta_id FK (un pago pertenece a una venta).
--  - medio_pago ENUM: 'efectivo', 'tarjeta', 'otro'.
--  - importe > 0. fecha_hora obligatoria.
--  - La suma de pagos = importe venta se valida en Java/fase 2.
--  - Conserva campos y comportamientos de `Pagos` anterior (documentar en Java).
-- ---------------------------------------------------------------------
CREATE TABLE pago_tienda (
  id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  venta_id        INT UNSIGNED NOT NULL,
  importe         DECIMAL(10,2) UNSIGNED NOT NULL,
  fecha_hora      DATETIME     NOT NULL,
  medio_pago      ENUM('efectivo','tarjeta','otro') NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_pago_tienda_venta FOREIGN KEY (venta_id)
    REFERENCES venta (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT chk_pago_importe_positivo CHECK (importe > 0)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 8: DEVOLUCIONES
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 24: devolucion
-- Origen: "Cada devolución registrada corresponde a una línea concreta de
-- una venta ya pagada e indica cantidad, motivo, fecha y hora, empleado que
-- la acepta e importe reintegrado. Si se devuelven productos de varias líneas,
-- se registran las devoluciones correspondientes a cada una."
--  - linea_venta_id FK (devolución sobre una línea concreta).
--  - cantidad: respeta modalidad (entera envasado, decimal granel con precisión).
--  - motivo: texto libre.
--  - importe_reintegrado: calculado desde precio_unitario de la línea_venta
--    (no precio vigente). Redondeo evita reintegrar más del importe de la línea.
--  - apta_reventa: BOOLEAN (mercancía apta para volver a venderse).
--  - Regla "cantidad total devuelta ≤ cantidad comprada" -> fase 2 (trigger o Java).
--  - Venta y devoluciones permiten reconstruir lo sucedido (no se borra ni modifica línea_venta).
-- ---------------------------------------------------------------------
CREATE TABLE devolucion (
  id                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  linea_venta_id    INT UNSIGNED NOT NULL,
  cantidad          DECIMAL(10,3) UNSIGNED NOT NULL,
  motivo            VARCHAR(255) NOT NULL,
  fecha_hora        DATETIME     NOT NULL,
  empleado_id       INT UNSIGNED NOT NULL,
  importe_reintegrado DECIMAL(10,2) UNSIGNED NOT NULL,
  apta_reventa      BOOLEAN      NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id),
  CONSTRAINT fk_devolucion_linea_venta FOREIGN KEY (linea_venta_id)
    REFERENCES linea_venta (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_devolucion_empleado FOREIGN KEY (empleado_id)
    REFERENCES empleado (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT chk_devolucion_cantidad_positiva CHECK (cantidad > 0),
  CONSTRAINT chk_devolucion_importe_positivo CHECK (importe_reintegrado > 0)
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 9: INCIDENCIAS DE TRABAJO
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 25: incidencia
-- Origen: "En cada estación se registran incidencias con una referencia
-- única, descripción, fecha y hora de apertura y estado. Al abrir una
-- incidencia puede no conocerse todavía quién la atenderá."
--  - referencia_unica UNIQUE global.
--  - estacion_id obligatoria. empleado_responsable_id NULLABLE (puede no tener asignado).
--  - estado ENUM: 'abierta', 'en_proceso', 'cerrada'.
--  - "No debe confundirse al responsable de la incidencia con quien
--    supervisa al empleado ni con sus funciones de trabajo."
-- ---------------------------------------------------------------------
CREATE TABLE incidencia (
  id                       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  referencia_unica         VARCHAR(30)  NOT NULL,
  estacion_id              INT UNSIGNED NOT NULL,
  descripcion              VARCHAR(500) NOT NULL,
  fecha_hora_apertura      DATETIME     NOT NULL,
  estado                   ENUM('abierta','en_proceso','cerrada') NOT NULL DEFAULT 'abierta',
  empleado_responsable_id  INT UNSIGNED NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_incidencia_referencia UNIQUE (referencia_unica),
  CONSTRAINT fk_incidencia_estacion FOREIGN KEY (estacion_id)
    REFERENCES estacion (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT,
  CONSTRAINT fk_incidencia_empleado FOREIGN KEY (empleado_responsable_id)
    REFERENCES empleado (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- =====================================================================
-- BLOQUE 10: HISTORIAL DE PRECIOS
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla 26: historial_precio
-- Origen: "Cada vez que se modifique realmente el precio de venta de un
-- producto, MySQL deberá registrar automáticamente el producto afectado,
-- el precio anterior, el nuevo y la fecha y hora del cambio."
--  - Trigger AFTER UPDATE ON producto (en 02_triggers.sql).
--  - No registra creación inicial, ni actualización al mismo precio,
--    ni cambios en otros campos (descripción, etc.).
--  - Con InnoDB + transacciones: si se deshace la transacción, la entrada
--    histórica también desaparece (requisito §127).
-- ---------------------------------------------------------------------
CREATE TABLE historial_precio (
  id                   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  producto_id          INT UNSIGNED NOT NULL,
  precio_anterior      DECIMAL(10,2) UNSIGNED NOT NULL,
  precio_nuevo         DECIMAL(10,2) UNSIGNED NOT NULL,
  fecha_hora_cambio    DATETIME     NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_historial_precio_producto FOREIGN KEY (producto_id)
    REFERENCES producto (id)
    ON DELETE RESTRICT
    ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- =====================================================================
-- FIN DE 01_esquema.sql
-- =====================================================================