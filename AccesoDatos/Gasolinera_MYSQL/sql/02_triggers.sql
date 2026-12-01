-- =====================================================================
-- 02_triggers.sql
-- Triggers obligatorios y opcionales - Fase 1
-- Acceso a Datos - 2.º DAM
--
-- ORDEN DE EJECUCIÓN: tras 01_esquema.sql
--   01_esquema.sql -> 02_triggers.sql -> 03_datos.sql
--
-- REQUISITOS DEL ENUNCIADO:
--  * Trigger OBLIGATORIO: historial de precios (AFTER UPDATE ON producto)
--    - Registra producto_id, precio_anterior, precio_nuevo, fecha_hora_cambio
--    - Solo si cambia REALMENTE el precio_venta (NEW.precio_venta <> OLD.precio_venta)
--    - NO registra creación inicial (no hay OLD en INSERT)
--    - NO registra si se actualiza al mismo precio
--    - NO registra si cambian otros campos (descripción, estado, modalidad...)
--    - Con InnoDB + transacciones: ROLLBACK revierte también la entrada histórica
--  * Triggers OPCIONALES (ampliación fase posterior, §131 enunciado):
--    - Registro de existencias al aceptar devolución apta para reventa
--    - Bloqueo de modificación de líneas de venta ya cerradas (pagadas)
-- =====================================================================

USE gasolinera;

-- =====================================================================
-- TRIGGER OBLIGATORIO: Historial de cambios de precio
-- =====================================================================

DROP TRIGGER IF EXISTS trg_producto_historial_precio;

DELIMITER //

CREATE TRIGGER trg_producto_historial_precio
AFTER UPDATE ON producto
FOR EACH ROW
BEGIN
    -- Solo actuar si el precio de venta ha cambiado realmente
    -- (comparación numérica exacta; DECIMAL evita problemas de precisión)
    IF NEW.precio_venta <> OLD.precio_venta THEN
        INSERT INTO historial_precio (
            producto_id,
            precio_anterior,
            precio_nuevo,
            fecha_hora_cambio
        ) VALUES (
            NEW.id,
            OLD.precio_venta,
            NEW.precio_venta,
            NOW()  -- fecha y hora del cambio confirmado
        );
    END IF;
END;
//

DELIMITER ;

-- =====================================================================
-- TRIGGERS OPCIONALES (ampliación fase posterior)
-- =====================================================================
-- NOTA: Estos triggers son propuestas para fase 2. Se incluyen aquí
-- documentados pero COMENTADOS para que no se ejecuten en esta entrega.
-- Descomentar y ajustar cuando se implemente la gestión de existencias
-- y el bloqueo de líneas de venta cerradas.
-- =====================================================================

-- ---------------------------------------------------------------------
-- OPCIONAL 1: Registro de existencias al aceptar devolución apta para reventa
-- ---------------------------------------------------------------------
-- Requisito: "un trigger que registre una entrada de existencias cuando
-- se acepte una devolución apta para la venta"
--
-- IMPLEMENTACIÓN: Requiere una tabla `existencia` o `movimiento_stock`
-- que NO existe en el esquema actual (fase 1). Cuando se cree:
--
-- CREATE TABLE movimiento_stock (
--   id                 INT UNSIGNED NOT NULL AUTO_INCREMENT,
--  producto_id         INT UNSIGNED NOT NULL,
--  tipo_movimiento     ENUM('entrada','salida','ajuste','devolucion') NOT NULL,
--  cantidad            DECIMAL(10,3) NOT NULL,
--  referencia_origen   VARCHAR(50),  -- ej: 'devolucion_123'
--  fecha_hora          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
--  PRIMARY KEY (id),
--  FK producto_id -> producto(id) RESTRICT
-- ) ENGINE=InnoDB;
--
-- Trigger (descomentar cuando exista la tabla):
--
-- DROP TRIGGER IF EXISTS trg_devolucion_entrada_stock;
-- DELIMITER //
-- CREATE TRIGGER trg_devolucion_entrada_stock
-- AFTER INSERT ON devolucion
-- FOR EACH ROW
-- BEGIN
--     IF NEW.apta_reventa = TRUE THEN
--         INSERT INTO movimiento_stock (
--             producto_id,
--             tipo_movimiento,
--             cantidad,
--             referencia_origen,
--             fecha_hora
--         )
--         SELECT
--             lv.producto_id,
--             'devolucion',
--             NEW.cantidad,
--             CONCAT('devolucion_', NEW.id),
--             NEW.fecha_hora
--         FROM linea_venta lv
--         WHERE lv.id = NEW.linea_venta_id;
--     END IF;
-- END;
-- //
-- DELIMITER ;


-- ---------------------------------------------------------------------
-- OPCIONAL 2: Bloqueo de modificación de líneas de venta ya cerradas (pagadas)
-- ---------------------------------------------------------------------
-- Requisito: "un mecanismo que impida modificar las líneas de ventas ya cerradas"
--
-- IMPLEMENTACIÓN: BEFORE UPDATE/DELETE ON linea_venta
-- Verificar que la venta asociada NO esté en estado 'pagado'.
-- Si lo está, lanzar error (SIGNAL SQLSTATE '45000').
--
-- Trigger (descomentar para activar):
--
-- DROP TRIGGER IF EXISTS trg_linea_venta_bloquear_si_pagada;
-- DELIMITER //
-- CREATE TRIGGER trg_linea_venta_bloquear_si_pagada
-- BEFORE UPDATE ON linea_venta
-- FOR EACH ROW
-- BEGIN
--     DECLARE v_estado_cobro ENUM('pendiente','parcial','pagado');
--     SELECT estado_cobro INTO v_estado_cobro
--     FROM venta WHERE id = OLD.venta_id;
--     IF v_estado_cobro = 'pagado' THEN
--         SIGNAL SQLSTATE '45000'
--         SET MESSAGE_TEXT = 'No se puede modificar una línea de venta ya pagada';
--     END IF;
-- END;
-- //
-- DELIMITER ;
--
-- DROP TRIGGER IF EXISTS trg_linea_venta_borrar_si_pagada;
-- DELIMITER //
-- CREATE TRIGGER trg_linea_venta_borrar_si_pagada
-- BEFORE DELETE ON linea_venta
-- FOR EACH ROW
-- BEGIN
--     DECLARE v_estado_cobro ENUM('pendiente','parcial','pagado');
--     SELECT estado_cobro INTO v_estado_cobro
--     FROM venta WHERE id = OLD.venta_id;
--     IF v_estado_cobro = 'pagado' THEN
--         SIGNAL SQLSTATE '45000'
--         SET MESSAGE_TEXT = 'No se puede borrar una línea de venta ya pagada';
--     END IF;
-- END;
-- //
-- DELIMITER ;


-- =====================================================================
-- VERIFICACIÓN RÁPIDA DEL TRIGGER OBLIGATORIO
-- =====================================================================
-- Para probar manualmente tras ejecutar 03_datos.sql:
--
-- -- 1. Ver precio actual
-- SELECT id, referencia_comercial, precio_venta FROM producto WHERE id = 1;
--
-- -- 2. Cambiar precio (debe generar entrada en historial_precio)
-- UPDATE producto SET precio_venta = 1.95 WHERE id = 1;
--
-- -- 3. Ver historial
-- SELECT * FROM historial_precio WHERE producto_id = 1;
--
-- -- 4. "Cambiar" al mismo precio (NO debe generar entrada)
-- UPDATE producto SET precio_venta = 1.95 WHERE id = 1;
-- SELECT COUNT(*) FROM historial_precio WHERE producto_id = 1;  -- sigue 1
--
-- -- 5. Cambiar descripción (NO debe generar entrada)
-- UPDATE producto SET descripcion = 'Nueva descrip' WHERE id = 1;
-- SELECT COUNT(*) FROM historial_precio WHERE producto_id = 1;  -- sigue 1
--
-- -- 6. Transacción con rollback (entrada histórica desaparece)
-- START TRANSACTION;
-- UPDATE producto SET precio_venta = 2.00 WHERE id = 1;
-- SELECT COUNT(*) FROM historial_precio WHERE producto_id = 1;  -- 2
-- ROLLBACK;
-- SELECT COUNT(*) FROM historial_precio WHERE producto_id = 1;  -- vuelve a 1
--
-- =====================================================================
-- FIN DE 02_triggers.sql
-- =====================================================================