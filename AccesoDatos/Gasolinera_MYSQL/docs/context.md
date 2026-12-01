# Contexto: Gasolinera MySQL (Fase 1) — Estado REAL

**Última actualización:** 01/12/2026  
**Proyecto:** `/Users/luuu/Documents/LuisBrailleDAM2/AccesoDatos/Gasolinera_MYSQL/`  
**Rama Git:** `main` · Commit actual: `96e7fec` (Fase 1: bloque 2 en curso)

---

## 1. Estructura del proyecto

```
Gasolinera_MYSQL/
├── docs/
│   ├── context.md                 # ESTE FICHERO
│   ├── justificaciones.md         # Decisiones de diseño
│   └── Caso_practico_Gasolinera_MySQL_Fase_1.md  # Enunciado completo (NO TOCAR)
├── sql/
│   └── 01_esquema.sql             # Creación de tablas(No completo 7tablas)
├── src/                           # Modelo Java ACTUAL (heredado de Gasolinera2)
│   ├── Main.java
│   ├── Clientes.java
│   ├── PagosRepostaje.java
│   ├── InterfazFicheros.java
│   ├── GestionFicherosJSON.java   # Implementación activa
│   ├── GestionFicherosCSV.java    # Legacy, se mantiene por compatibilidad
│   ├── GestionClientes.java
│   ├── GestionPagos.java
│   ├── Menu.java
│   └── MigrarCSVToJson.java
├── datos/                         # CSV originales
├── datosJSON/                     # JSON migrado
├── graphify-out/                  # Análisis de dependencias (auto-generado)
├── Readme.md                      # Documentación usuario final
└── Gasolinera2.iml
```

**Nota clave:** El código Java **NO usa MySQL/JDBC**. Es la versión CSV/JSON heredada (`Gasolinera2`). El diseño relacional (`01_esquema.sql`) vive en paralelo, sin código Java que lo mapee aún.

---

## 2. Especificidades de proyecto 

| Aspecto                      | Detalle concreto                                                                                                               |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| **Paquete base Java**        | *Sin paquete* (clases en `default package` — heredado, pendiente refactor a `es.iesluisbraille.accesodatos.gasolinera`)        |
| **Persistencia actual**      | Ficheros JSON en `datosJSON/` (activa) + CSV en `datos/` (legacy)                                                              |
| **Interfaz de persistencia** | `InterfazFicheros` → `GestionFicherosJSON` (implementa) / `GestionFicherosCSV` (legacy)                                        |
| **Modelo de dominio actual** | 2 clases: `Clientes` (id, nombre, teléfono, matrícula) + `PagosRepostaje` (id, idCliente, fecha, importe, litros, combustible) |
| **Menú interactivo**         | Consola (`Scanner`), 6 opciones: alta cliente, listar, buscar, crear pago, listar pagos, salir                                 |
| **Migración CSV→JSON**       | Automática al arranque (`MigrarCSVToJson.migrar()`) si no existe `datosJSON/`                                                  |
| **ID autoincremental**       | En memoria: `ultimoId()` recorre la lista y suma 1 (no BD)                                                                     |
| **Ordenación**               | `Clientes` por nombre (case-insensitive) + id; `PagosRepostaje` por fecha descendente + id                                     |
| **Validaciones**             | Matrícula única, decimales a 2 dígitos, fecha `dd/MM/yyyy`, campos no vacíos                                                   |


---

## 3. Completado (checkpoint para nueva sesión)

### 3.1 Base de datos — `sql/01_esquema.sql` ✅
**Bloque 1: Estaciones y surtidores (CERRADO)**
- [x] `estacion` — código único, nombre, dirección, teléfono, fecha_apertura
- [x] `tipo_combustible` — tabla catálogo (diseño propio, no en enunciado)
- [x] `configuracion_facturacion` — 1:1 con estación (UNIQUE en `estacion_id`), serie, siguiente_numero, texto_pie (opcional)
- [x] `surtidor` — código_equipo único, numero_visible único por estación, tipo_combustible_id FK, estado_servicio ENUM, estacion_id FK

**Bloque 2: Personal (EN CURSO — bases creadas)**
- [x] `empleado` — numero_interno único, documento_identidad único, email único, estacion_id FK, **SIN columna supervisor aún**
- [x] `tipo_funcion` — catálogo: cajero, expendedor, responsable_tienda, jefe_estación (extensible)
- [x] `asignacion_funcion` — periodo por fila (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin nullable), **SIN UNIQUE parcial aún**

### 3.2 Justificaciones documentadas (`docs/justificaciones.md`) ✅
- [x] Por qué `tipo_combustible` tabla aparte (extensibilidad gas/eléctrico)
- [x] Por qué `configuracion_facturacion` 1:1 con UNIQUE en FK (regla "exactamente una")
- [x] Por qué `surtidor.estado_servicio` ENUM con default 'no disponible'
- [x] Por qué `empleado.documento_identidad` y `email` UNIQUE (deducción, no en enunciado)
- [x] Por qué `asignacion_funcion` guarda `tipo_funcion_id` duplicado (vista rápida + historial)
- [x] Estilo global: PK `INT UNSIGNED AUTO_INCREMENT`, FK `RESTRICT`, `VARCHAR` textos, `DATE` fechas

### 3.3 Código Java heredado funcional ✅
- [x] Compila y ejecuta en IntelliJ (Java 21)
- [x] Menú completo: CRUD clientes + pagos en JSON
- [x] Migración CSV→JSON operativa
- [x] CSV y JSON conviven (requisito: "conservar funcionalidades anteriores")

---

## 4. Justificaciones hechas (resumen para no releer `justificaciones.md`)

| Decisión | Frase enunciado / Origen | Justificación breve |
|----------|--------------------------|---------------------|
| `tipo_combustible` tabla catálogo | "tipo de combustible dispensado" + "empresa prevé añadir otras funciones" | Permite añadir gas/eléctrico sin ALTER TABLE |
| `configuracion_facturacion` 1:1 obligatoria | "Una estación debe tener exactamente una ficha y una ficha solo puede corresponder a una estación" | UNIQUE en `estacion_id` + FK NOT NULL; limitación: BD no impide estación sin ficha (fase 2: transacción) |
| `surtidor.numero_visible` UNIQUE compuesto | "Dos surtidores de una misma estación no pueden tener el mismo número visible; ese número sí puede repetirse en estaciones distintas" | `UNIQUE (estacion_id, numero_visible)` |
| `surtidor.estado_servicio` ENUM 3 valores | "estado de servicio" + "averiado" + "Que un surtidor esté temporalmente averiado no significa que deje de pertenecer a ella" | Default 'no disponible' = alta sin habilitar; 'averiado' del enunciado; 'disponible' operativo |
| `empleado.documento_identidad` UNIQUE | "Cada empleado tiene un número interno único, documento de identidad..." | Deducción: una persona ≠ dos filas |
| `empleado.email` UNIQUE | "datos de contacto" | Correo individual; teléfono NO único (fijo compartido) |
| `asignacion_funcion` periodo por fila + `tipo_funcion_id` duplicado | "De cada periodo deben conservarse la fecha de inicio, la fecha de fin cuando termine y las condiciones específicas... El historial anterior debe permanecer intacto" | Una fila = un periodo; `tipo_funcion_id` aquí evita join para listar asignaciones |
| PK siempre `INT UNSIGNED AUTO_INCREMENT` | "Todas las tablas [...] tendrán una clave primaria formada por un único entero autoincremental" | Regla explícita del enunciado |
| FK `ON DELETE RESTRICT / ON UPDATE RESTRICT` | "se conserva el rastro de lo ocurrido" | MySQL rechaza borrado/cambio si hay datos relacionados |

---

## 5. Checklist PENDIENTES (orden de ejecución)

### 5.1 Bloque 2 — Personal (completar)
- [ ] **5.1.1** Decidir UNIQUE parcial en `asignacion_funcion`: `UNIQUE (empleado_id, tipo_funcion_id, fecha_inicio)` — *debate pendiente (ver §6.1)*
- [ ] **5.1.2** Crear 4 tablas específicas de función (cada una FK UNIQUE → `asignacion_funcion.id`):
  - [ ] `funcion_cajero` — `limite_devoluciones` (DECIMAL UNSIGNED)
  - [ ] `funcion_expendedor` — `numero_acreditacion` (VARCHAR), `caducidad_acreditacion` (DATE)
  - [ ] `funcion_responsable_tienda` — `presupuesto_compras` (DECIMAL UNSIGNED)
  - [ ] `funcion_jefe_estacion` — `nivel_autorizacion` (TINYINT UNSIGNED / VARCHAR)
- [ ] **5.1.3** Supervisión: añadir `supervisor_id` FK autoreferente en `empleado` (NULLABLE, UNIQUE no, CHECK `supervisor_id <> id`)
  - *Nota: ciclos no se resuelven en BD (fase 2)*

### 5.2 Bloques 3–10 — Diseño relacional (pendientes en orden)
- [ ] **5.2.1** Bloque 3: Clientes y tarjetas — `cliente`, `tarjeta_fidelizacion`, asignación 1:1 opcional con fechas
- [ ] **5.2.2** Bloque 4: Productos — `producto` (modalidad ENUM 'envasado'/'granel'), `producto_envasado` (formato), `producto_granel` (precision_pesada), validación cantidad en Java
- [ ] **5.2.3** Bloque 5: Proveedores — `proveedor`, `suministro` (proveedor_id, producto_id, ref_proveedor, precio_compra, plazo_entrega), reglas "al menos uno"
- [ ] **5.2.4** Bloque 6: Campañas — `campaña`, `inscripcion_campaña` (cliente_id, campaña_id, fecha_inscripcion UNIQUE compuesto)
- [ ] **5.2.5** Bloque 7: Ventas y pagos — `venta` (referencia_ticket UNIQUE global, estacion_id, empleado_id, cliente_id nullable, fecha_hora, estado_cobro), `linea_venta` (venta_id, numero_orden, producto_id, cantidad, precio_unitario, importe), `pago_tienda` (venta_id, importe, fecha_hora, medio_pago)
- [ ] **5.2.6** Bloque 8: Devoluciones — `devolucion` (linea_venta_id, cantidad, motivo, fecha_hora, empleado_id, importe_reintegrado, apta_reventa), reglas acumulación ≤ comprado
- [ ] **5.2.7** Bloque 9: Incidencias — `incidencia` (referencia_unica, estacion_id, descripcion, fecha_hora_apertura, estado, empleado_responsable_id nullable)
- [ ] **5.2.8** Bloque 10: Historial precios — `historial_precio` (producto_id, precio_anterior, precio_nuevo, fecha_hora_cambio) + **TRIGGER obligatorio** `AFTER UPDATE ON producto`

### 5.3 Scripts SQL faltantes
- [ ] `02_triggers.sql` — Trigger historial precios (obligatorio) + opcionales (existencias devolución, bloqueo líneas venta)
- [ ] `03_datos.sql` — ≥5 registros/tabla principal, ≥10 líneas venta, casos de prueba enumerados en enunciado
- [ ] `04_comprobaciones.sql` — Pruebas con resultados esperados y errores deliberados

### 5.4 Modelo Java nuevo (MySQL/JDBC) — *Fase 1: solo clases de dominio, sin DAO*
- [ ] Paquete `es.iesluisbraille.accesodatos.gasolinera.modelo` (refactor desde default package)
- [ ] Clases dominio ≥15: Estación, ConfigFacturacion, Surtidor, TipoCombustible, Empleado, TipoFuncion, AsignacionFuncion, 4 tablas específicas, Supervisión, Cliente, Tarjeta, Producto (jerarquía modalidad), Proveedor, Suministro, Campaña, Inscripcion, Venta, LineaVenta, PagoTienda, Devolucion, Incidencia, HistorialPrecio
- [ ] Validación cantidades + cálculo importe según modalidad (demo sin BD)
- [ ] Mantener CSV/JSON funcionando (interfaces existentes)

### 5.5 Entregables documentación
- [ ] `README.md` técnico (requisitos, conexión JDBC sin credenciales, orden ejecución, demo Java)
- [ ] `AGENTS.md` (info para agentes/IA)
- [ ] `AUDITORIA_IA.odt` (3 intervenciones: 1 diseño, 1 comprobación, 1 libre)
- [ ] Diccionario de datos + lista reglas (garantizada/pendiente)

---

## 6. Checklist DEBATES PENDIENTES (requieren decisión tuya)

| # | Tema | Opciones | Trade-offs | Estado |
|---|------|----------|------------|--------|
| **6.1** | **UNIQUE parcial en `asignacion_funcion`** | A) Añadir `UNIQUE (empleado_id, tipo_funcion_id, fecha_inicio)`<br>B) No añadir (solo FK) | A) Evita duplicados exactos de periodo, no detecta solapes<br>B) Más flexible, validación en Java/fase 2 | 🔴 **PENDIENTE** — context.md anterior dice "estaba pendiente de mi respuesta" |
| **6.2** | **Tipo `nivel_autorizacion` en `funcion_jefe_estacion`** | A) `TINYINT UNSIGNED` (1–5)<br>B) `VARCHAR(20)` ('basico','avanzado','total') | A) Orden natural, menos espacio<br>B) Legible, extensible sin migración | 🔴 PENDIENTE |
| **6.3** | **Supervisión: CHECK `supervisor_id <> id`** | A) Añadir `CHECK (supervisor_id <> id)` en `empleado`<br>B) Solo validación en Java | A) BD rechaza auto-supervisión directa<br>B) Ciclos indirectos igual requieren Java; CHECK no soporta subconsultas en MySQL < 8.0.16 | 🔴 PENDIENTE |
| **6.4** | **`texto_pie` en `configuracion_facturacion` nullable vs NOT NULL** | A) NULL (actual — "puede faltar")<br>B) NOT NULL DEFAULT '' | A) Semántica: no hay texto vs texto vacío<br>B) Simplifica consultas, evita NULL | 🟡 Baja prioridad — ya decidido NULL en 01_esquema.sql |
| **6.5** | **Referencia ticket única global: longitud y formato** | A) `serie (≤20) + '-' + número (≤10)` → VARCHAR(31)<br>B) UUID / hash<br>C) Secuencia global única | A) Cumple "serie por estación + contador + única empresa"<br>B) Única pero no legible<br>C) Requiere tabla secuencias / BD | 🔴 PENDIENTE — bloque 7 |
| **6.6** | **Modelo Java: herencia `Producto` vs composición** | A) `Producto` abstracto + `ProductoEnvasado` / `ProductoGranel` (herencia)<br>B) `Producto` + `Modalidad` enum + campos opcionales + estrategia validación | A) Limpio OO, polimorfismo en `validarCantidad()` / `calcularImporte()`<br>B) Más simple, una tabla `producto` con campos nullable | 🔴 PENDIENTE — afecta ≥15 clases |
| **6.7** | **Migración paquete Java: ¿ahora o al final?** | A) Refactor ya a `es.iesluisbraille.accesodatos.gasolinera.*`<br>B) Mantener default package hasta integrar JDBC | A) Limpio desde ahora, evita deuda técnica<br>B) Menos riesgo de romper CSV/JSON actuales | 🟡 Recomendado A (paquete base ya definido en context genérico) |

---

## 7. Próximo paso inmediato al abrir sesión

1. **Resolver §6.1** (UNIQUE parcial `asignacion_funcion`) — decisión binaria, desbloquea 5.1.1
2. **Diseñar §5.1.2** (4 tablas específicas función) — una por una, con columnas, tipos, FK UNIQUE a `asignacion_funcion.id`
3. **Implementar §5.1.3** (columna `supervisor_id` en `empleado`) — ALTER TABLE + CHECK opcional

---

## 8. Notas de continuidad (para no perder el hilo)

- **No tocar** `Caso_practico_Gasolinera_MySQL_Fase_1.md` ni `justificaciones.md` (fuentes de verdad)
- **No borrar** `GestionFicherosCSV.java` ni `datos/` — requisito: "conservar funcionalidades anteriores"
- **Probar** `01_esquema.sql` en MySQL real antes de seguir (pendiente §5.3)
- **Graphify** se regenera solo: `graphify update .` tras cambios en `src/`
- **Commit actual** `96e7fec` = punto de partida Fase 1 bloque 2