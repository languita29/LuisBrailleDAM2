-- =====================================================================
-- 01_esquema.sql
-- Ampliación de la aplicación de gasolinera con MySQL - Fase 1
-- Acceso a Datos - 2.º DAM
--
-- ESTADO: PARCIAL. Contiene solo el bloque 1 del diseño:
--   estaciones, ficha de facturación, tipos de combustible y surtidores.
--   Los demás bloques (personal, clientes, productos, proveedores,
--   campañas, ventas, devoluciones, incidencias, historial de precios)
--   se añadirán en las siguientes sesiones.
--
-- ORDEN DE EJECUCIÓN DE LOS SCRIPTS (cuando estén todos):
--   01_esquema.sql -> 02_triggers.sql -> 03_datos.sql
--   (04_comprobaciones.sql se ejecuta aparte, después de los tres anteriores)
--
-- NOTAS IMPORTANTES:
--  * Motor InnoDB en todas las tablas (necesario para claves foráneas y
--    transacciones).
--  * Todas las tablas tienen como clave primaria un único entero
--    autoincremental (regla del enunciado: "Todas las tablas [...]
--    tendrán una clave primaria formada por un único entero
--    autoincremental").
--  * Las referencias de negocio (codigo, codigo_equipo...) se mantienen
--    únicas con UNIQUE, pero no son clave primaria.
--  * Tipos de columna decididos: textos VARCHAR (teléfono también, para
--    conservar prefijo y espacios), fechas DATE, números enteros sin
--    signo (no hay tickets ni surtidores con número negativo).
--  * Claves foráneas con ON DELETE RESTRICT y ON UPDATE RESTRICT: MySQL
--    rechaza borrar o cambiar el id de algo que tiene datos relacionados,
--    para conservar el rastro de lo ocurrido.
--  * Nombre de la base de datos: gasolinera (si choca con otra, se
--    cambia solo en las dos primeras sentencias de este script y en la
--    conexión JDBC).
--  * Las tablas se crean en orden: primero las que no apuntan a ninguna
--    otra, después las que apuntan a ellas.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS gasolinera
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE gasolinera;

-- ---------------------------------------------------------------------
-- Tabla 1: estacion
-- Origen en el enunciado: "De cada una necesita conocer su código
-- interno, que no se repite en la empresa, su nombre comercial,
-- dirección, teléfono y fecha de apertura."
-- Decisión: todas las columnas son obligatorias (el texto dice que la
-- empresa "necesita conocer" todos esos datos y no indica que alguno
-- sea opcional).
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
-- NO sale del enunciado: se crea por decisión de diseño para poder
-- añadir combustibles nuevos (gas, eléctrico...) sin cambiar el esquema.
-- Ver justificaciones.md.
-- ---------------------------------------------------------------------
CREATE TABLE tipo_combustible (
  id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50)  NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_tipo_combustible_nombre UNIQUE (nombre)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tabla 3: configuracion_facturacion (la "ficha" de cada estación)
-- Origen en el enunciado: "Cada estación dispone de una ficha propia de
-- configuración de facturación, con un código de configuración único, la
-- serie de sus tickets, el siguiente número que debe utilizar y el texto
-- que aparece al pie de los justificantes."
-- Regla: "Una estación debe tener exactamente una ficha y una ficha solo
-- puede corresponder a una estación."
--  - estacion_id es clave foránea hacia estacion.id, obligatoria y UNIQUE:
--    no hay fichas sin estación y una estación no puede tener dos fichas.
--  - texto_pie es opcional (decisión propia, ver justificaciones.md).
-- LIMITACIÓN: la base de datos no impide que exista una estación sin
-- ficha. Se resolverá en la fase 2 dando de alta estación y ficha dentro
-- de una misma transacción.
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
-- Origen en el enunciado: "De cada surtidor se conserva un código de
-- equipo único en toda la empresa, su número visible dentro de la
-- estación, el tipo de combustible dispensado y su estado de servicio."
-- Reglas:
--  - "Un surtidor pertenece siempre a una única estación y no se
--    registran equipos que todavía no tengan destino" -> estacion_id
--    obligatoria, SIN UNIQUE (una estación tiene varios surtidores).
--  - "Dos surtidores de una misma estación no pueden tener el mismo
--    número visible; ese número sí puede repetirse en estaciones
--    distintas" -> UNIQUE compuesto (estacion_id, numero_visible).
--  - "Que un surtidor esté temporalmente averiado no significa que deje
--    de pertenecer a ella" -> el estado es una columna, no se borra.
--  - estado_servicio: lista cerrada con tres valores. Solo "averiado"
--    sale del enunciado; por defecto "no disponible" (un surtidor recién
--    dado de alta aún no está habilitado). Ver justificaciones.md.
--  - tipo_combustible_id: clave foránea obligatoria, SIN UNIQUE (varios
--    surtidores pueden dispensar el mismo combustible).
-- LIMITACIÓN: la base de datos no impide que una estación se quede sin
-- surtidores ("Cada estación tiene al menos un surtidor [...] No se
-- permite retirar su último surtidor"). Se resolverá en la fase 2.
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
