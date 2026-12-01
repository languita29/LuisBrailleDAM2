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
│   ├── 01_esquema.sql             # ✅ COMPLETO (26 tablas, bloques 1–10)
│   ├── 02_triggers.sql            # ✅ Trigger obligatorio historial_precio + opcionales documentados
│   ├── 03_datos.sql               # ✅ Datos ejemplo (≥5/tabla, ≥11 líneas venta, casos §178–193)
│   └── 04_comprobaciones.sql      # ✅ Pruebas trigger, errores deliberados, reglas pendientes
├── src/                           # Modelo Java ACTUAL
│   ├── Main.java                  # Heredado CSV/JSON (funciona)
│   ├── Clientes.java              # Heredado CSV/JSON
│   ├── PagosRepostaje.java        # Heredado CSV/JSON
│   ├── InterfazFicheros.java      # Heredado CSV/JSON
│   ├── GestionFicherosJSON.java   # Heredado CSV/JSON (activa)
│   ├── GestionFicherosCSV.java    # Heredado CSV/JSON (legacy)
│   ├── GestionClientes.java       # Heredado CSV/JSON
│   ├── GestionPagos.java          # Heredado CSV/JSON
│   ├── Menu.java                  # Heredado CSV/JSON
│   ├── MigrarCSVToJson.java       # Heredado CSV/JSON
│   │
│   ├── TipoCombustible.java       # ✅ NUEVO dominio
│   ├── TipoFuncion.java           # ✅ NUEVO dominio
│   ├── Estacion.java              # ✅ NUEVO dominio
│   ├── ConfigFacturacion.java     # ✅ NUEVO dominio
│   ├── Surtidor.java              # ✅ NUEVO dominio
│   ├── Empleado.java              # ✅ NUEVO dominio (supervisorId recursivo)
│   ├── AsignacionFuncion.java     # ✅ NUEVO dominio (solapaCon)
│   ├── FuncionCajero.java         # ✅ NUEVO dominio
│   ├── FuncionExpendedor.java     # ✅ NUEVO dominio
│   ├── FuncionResponsableTienda.java # ✅ NUEVO dominio
│   ├── FuncionJefeEstacion.java   # ✅ NUEVO dominio
│   ├── Cliente.java               # ✅ NUEVO dominio
│   ├── TarjetaFidelizacion.java   # ✅ NUEVO dominio
│   ├── Producto.java              # ✅ NUEVO dominio (abstracto)
│   ├── ProductoEnvasado.java      # ✅ NUEVO dominio
│   ├── ProductoGranel.java        # ✅ NUEVO dominio
│   ├── Proveedor.java             # ✅ NUEVO dominio
│   ├── Suministro.java            # ✅ NUEVO dominio
│   ├── Campaña.java               # ✅ NUEVO dominio
│   ├── InscripcionCampaña.java    # ✅ NUEVO dominio
│   ├── Venta.java                 # ✅ NUEVO dominio
│   ├── LineaVenta.java            # ✅ NUEVO dominio
│   ├── PagoTienda.java            # ✅ NUEVO dominio
│   ├── Devolucion.java            # ✅ NUEVO dominio
│   ├── Incidencia.java            # ✅ NUEVO dominio
│   ├── HistorialPrecio.java       # ✅ NUEVO dominio
│   └── DemoValidacionProductos.java # ✅ Demo §157 (polimorfismo validación)
├── datos/                         # CSV originales
├── datosJSON/                     # JSON migrado
├── graphify-out/                  # Análisis de dependencias (auto-generado)
├── Readme.md                      # Documentación usuario final
└── Gasolinera2.iml
```

**Nota clave:** El código Java **NO usa MySQL/JDBC** (eso es Fase 2). Fase 1 = solo clases de dominio + demo validación. CSV/JSON heredado convive intacto.

---

## 2. Especificidades de proyecto 

| Aspecto                      | Detalle concreto                                                                                                               |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| **Paquete base Java**        | *Sin paquete* (default package — heredado, NO se refactoriza en Fase 1)                                                        |
| **Persistencia actual**      | Ficheros JSON en `datosJSON/` (activa) + CSV en `datos/` (legacy)                                                              |
| **Interfaz de persistencia** | `InterfazFicheros` → `GestionFicherosJSON` / `GestionFicherosCSV`                                                               |
| **Modelo dominio heredado**  | 2 clases: `Clientes`, `PagosRepostaje` (CSV/JSON)                                                                              |
| **Modelo dominio NUEVO**     | **26 clases** (ver §3.4) correspondientes a 26 tablas BD                                                                       |
| **Menú interactivo**         | Consola (`Scanner`), 6 opciones: alta cliente, listar, buscar, crear pago, listar pagos, salir                                 |
| **Migración CSV→JSON**       | Automática al arranque (`MigrarCSVToJson.migrar()`) si no existe `datosJSON/`                                                  |
| **ID autoincremental**       | En memoria: `ultimoId()` recorre la lista y suma 1 (no BD)                                                                     |
| **Ordenación**               | `Clientes` por nombre (case-insensitive) + id; `PagosRepostaje` por fecha descendente + id                                     |
| **Validaciones heredadas**   | Matrícula única, decimales a 2 dígitos, fecha `dd/MM/yyyy`, campos no vacíos                                                   |
| **Validación NUEVA (demo)**  | Polimorfismo `Producto` → `ProductoEnvasado` (enteros) / `ProductoGranel` (decimales con precisión), redondeo 2 decimales      |

---

## 3. Completado (checkpoint para nueva sesión)

### 3.1 Base de datos — `sql/01_esquema.sql` ✅ **COMPLETO (bloques 1–10, 26 tablas)**

**Bloque 1: Estaciones y surtidores**
- [x] `estacion` — código único, nombre, dirección, teléfono, fecha_apertura
- [x] `tipo_combustible` — tabla catálogo (extensible gas/eléctrico)
- [x] `configuracion_facturacion` — 1:1 con estación (UNIQUE en `estacion_id`), serie, siguiente_numero, texto_pie (opcional)
- [x] `surtidor` — código_equipo único, numero_visible único por estación, tipo_combustible_id FK, estado_servicio ENUM, estacion_id FK

**Bloque 2: Personal**
- [x] `empleado` — numero_interno único, documento_identidad único, email único, estacion_id FK, **supervisor_id FK autoreferente NULLABLE + CHECK supervisor_id <> id**
- [x] `tipo_funcion` — catálogo: cajero, expendedor, responsable_tienda, jefe_estacion (extensible)
- [x] `asignacion_funcion` — periodo por fila (empleado_id, tipo_funcion_id, fecha_inicio, fecha_fin nullable), **SIN UNIQUE parcial (decisión B §6.1)**
- [x] `funcion_cajero` — limite_devoluciones (DECIMAL UNSIGNED), FK UNIQUE a asignacion_funcion
- [x] `funcion_expendedor` — numero_acreditacion, caducidad_acreditacion, FK UNIQUE
- [x] `funcion_responsable_tienda` — presupuesto_compras, FK UNIQUE
- [x] `funcion_jefe_estacion` — nivel_autorizacion VARCHAR(20) 'basico'/'avanzado'/'total' + CHECK (decisión B §6.2), FK UNIQUE

**Bloque 3: Clientes y tarjetas**
- [x] `cliente` — código único, nombre, telefono/email nullable
- [x] `tarjeta_fidelizacion` — numero_tarjeta único, fecha_emision, cliente_id nullable + UNIQUE, fecha_asignacion

**Bloque 4: Productos (2 modalidades)**
- [x] `producto` — referencia_comercial única, descripcion, precio_venta >0 CHECK, modalidad ENUM, estado ENUM
- [x] `producto_envasado` — formato_envase, FK UNIQUE a producto
- [x] `producto_granel` — precision_pesada (decimales permitidos), FK UNIQUE a producto

**Bloque 5: Proveedores**
- [x] `proveedor` — codigo_interno único, identificacion_fiscal única, razon_social, contacto
- [x] `suministro` — proveedor_id + producto_id UNIQUE, referencia_proveedor, precio_compra >0, plazo_entrega

**Bloque 6: Campañas**
- [x] `campaña` — código único, nombre, descripcion, fecha_inicio/fin CHECK fin>=inicio
- [x] `inscripcion_campaña` — cliente_id + campaña_id UNIQUE, fecha_inscripcion

**Bloque 7: Ventas y pagos**
- [x] `venta` — referencia_ticket UNIQUE global (VARCHAR(31) serie-numero), estacion_id, empleado_id, cliente_id nullable, fecha_hora, estado_cobro ENUM
- [x] `linea_venta` — venta_id + numero_orden UNIQUE, producto_id, cantidad, precio_unitario (snapshot), importe
- [x] `pago_tienda` — venta_id, importe, fecha_hora, medio_pago ENUM

**Bloque 8: Devoluciones**
- [x] `devolucion` — linea_venta_id, cantidad, motivo, fecha_hora, empleado_id, importe_reintegrado, apta_reventa

**Bloque 9: Incidencias**
- [x] `incidencia` — referencia_unica única, estacion_id, descripcion, fecha_hora_apertura, estado ENUM, empleado_responsable_id nullable

**Bloque 10: Historial precios**
- [x] `historial_precio` — producto_id, precio_anterior, precio_nuevo, fecha_hora_cambio + **trigger obligatorio en 02_triggers.sql**

### 3.2 Scripts SQL complementarios ✅
- [x] `02_triggers.sql` — Trigger `trg_producto_historial_precio` (AFTER UPDATE, solo si precio cambia) + opcionales documentados
- [x] `03_datos.sql` — ≥5 registros/tabla principal, 11 líneas venta, casos §178–193 + 17 errores deliberados comentados
- [x] `04_comprobaciones.sql` — Pruebas trigger (cambio real sí, mismo precio no, otro campo no, rollback revierte), consultas verificación §178–192, errores deliberados, reglas pendientes fase 2

### 3.3 Justificaciones documentadas (`docs/justificaciones.md`) ✅
- [x] Por qué `tipo_combustible` tabla aparte (extensibilidad)
- [x] Por qué `configuracion_facturacion` 1:1 con UNIQUE en FK
- [x] Por qué `surtidor.estado_servicio` ENUM 3 valores default 'no disponible'
- [x] Por qué `empleado.documento_identidad` y `email` UNIQUE (deducción)
- [x] Por qué `asignacion_funcion` guarda `tipo_funcion_id` duplicado
- [x] Estilo global: PK `INT UNSIGNED AUTO_INCREMENT`, FK `RESTRICT`, `VARCHAR` textos, `DATE` fechas
- [x] Decisiones §6.1 (no UNIQUE parcial), §6.2 (VARCHAR nivel), §6.3 (CHECK auto-supervisión)

### 3.4 Modelo Java NUEVO (Fase 1: solo dominio, sin DAO) ✅ **26 CLASES**

| # | Clase | Correspondencia BD | Métodos clave |
|---|---|---|---|
| 1 | `TipoCombustible` | `tipo_combustible` | `compareTo` por nombre |
| 2 | `TipoFuncion` | `tipo_funcion` | `compareTo` por nombre |
| 3 | `Estacion` | `estacion` | `compareTo` por código |
| 4 | `ConfigFacturacion` | `configuracion_facturacion` | `compareTo` por código_config |
| 5 | `Surtidor` | `surtidor` | `compareTo` por estacion+num_visible |
| 6 | `Empleado` | `empleado` | `tieneSupervisor()`, `esSupervisorDe()`, `compareTo` por nombre |
| 7 | `AsignacionFuncion` | `asignacion_funcion` | `estaActiva()`, `solapaCon()`, `compareTo` por empleado+fecha desc |
| 8 | `FuncionCajero` | `funcion_cajero` | `limiteDevoluciones` |
| 9 | `FuncionExpendedor` | `funcion_expendedor` | `acreditacionVigente()` |
| 10 | `FuncionResponsableTienda` | `funcion_responsable_tienda` | `presupuestoCompras` |
| 11 | `FuncionJefeEstacion` | `funcion_jefe_estacion` | `getNivelOrdinal()`, `puedeAutorizar()` |
| 12 | `Cliente` | `cliente` | `compareTo` por nombre |
| 13 | `TarjetaFidelizacion` | `tarjeta_fidelizacion` | `estaAsignada()`, `compareTo` por numero |
| 14 | `Producto` (abstract) | `producto` | `validarCantidad()`, `calcularImporte()` abstractos |
| 15 | `ProductoEnvasado` | `producto_envasado` | Valida **entero positivo**, `calcularImporte` |
| 16 | `ProductoGranel` | `producto_granel` | Valida **precisión pesada**, `calcularImporte` |
| 17 | `Proveedor` | `proveedor` | `compareTo` por codigo_interno |
| 18 | `Suministro` | `suministro` | `compareTo` por proveedor+producto |
| 19 | `Campaña` | `campaña` | `fechasValidas()`, `estaVigente()` |
| 20 | `InscripcionCampaña` | `inscripcion_campaña` | `compareTo` por cliente+campaña |
| 21 | `Venta` | `venta` | `esAnonima()`, `estaPagada()`, `compareTo` por fecha desc |
| 22 | `LineaVenta` | `linea_venta` | Snapshot precioUnitario+importe |
| 23 | `PagoTienda` | `pago_tienda` | Multipago por venta |
| 24 | `Devolucion` | `devolucion` | `aptaReventa`, importe desde precio original |
| 25 | `Incidencia` | `incidencia` | `tieneResponsable()`, `compareTo` por fecha desc |
| 26 | `HistorialPrecio` | `historial_precio` | Solo BD (trigger), no gestionado en Java |

**Demo §157:** `DemoValidacionProductos.java` ✅ compila y ejecuta — polimorfismo, validación enteros vs decimales con precisión, redondeo 2 decimales, excepciones.

### 3.5 Código Java heredado funcional ✅
- [x] Compila y ejecuta en IntelliJ (Java 21)
- [x] Menú completo: CRUD clientes + pagos en JSON
- [x] Migración CSV→JSON operativa
- [x] CSV y JSON conviven (requisito: "conservar funcionalidades anteriores")

---

## 4. Justificaciones hechas (resumen)

| Decisión | Frase enunciado / Origen | Justificación breve |
|----------|--------------------------|---------------------|
| `tipo_combustible` tabla catálogo | "tipo de combustible dispensado" + "empresa prevé añadir otras funciones" | Permite añadir gas/eléctrico sin ALTER TABLE |
| `configuracion_facturacion` 1:1 obligatoria | "Una estación debe tener exactamente una ficha..." | UNIQUE en `estacion_id` + FK NOT NULL; limitación: BD no impide estación sin ficha (fase 2: transacción) |
| `surtidor.numero_visible` UNIQUE compuesto | "Dos surtidores de una misma estación no pueden tener el mismo número visible..." | `UNIQUE (estacion_id, numero_visible)` |
| `surtidor.estado_servicio` ENUM 3 valores | "estado de servicio" + "averiado" + "no deja de pertenecer" | Default 'no disponible' = alta sin habilitar |
| `empleado.documento_identidad` UNIQUE | "Cada empleado tiene... documento de identidad" | Deducción: una persona ≠ dos filas |
| `empleado.email` UNIQUE | "datos de contacto" | Correo individual; teléfono NO único (fijo compartido) |
| `asignacion_funcion` periodo por fila + `tipo_funcion_id` duplicado | "De cada periodo deben conservarse... El historial anterior debe permanecer intacto" | Una fila = un periodo; `tipo_funcion_id` evita join |
| PK siempre `INT UNSIGNED AUTO_INCREMENT` | "Todas las tablas [...] tendrán una clave primaria formada por un único entero autoincremental" | Regla explícita del enunciado |
| FK `ON DELETE RESTRICT / ON UPDATE RESTRICT` | "se conserva el rastro de lo ocurrido" | MySQL rechaza borrado/cambio si hay datos relacionados |
| **§6.1: NO UNIQUE parcial** | "No se admiten periodos solapados" | UNIQUE solo evita mismo inicio, no solapes reales → validación Java/fase 2 |
| **§6.2: `nivel_autorizacion` VARCHAR** | "nivel de autorización para operaciones excepcionales" | Legible, extensible sin migración, CHECK en BD |
| **§6.3: CHECK `supervisor_id <> id`** | "Nadie puede supervisarse a sí mismo" | Costo cero, evita error directo; ciclos indirectos → Java |

---

## 5. Checklist PENDIENTES (actualizado)

### 5.1 Bloque 2 — Personal ✅ **COMPLETO**

### 5.2 Bloques 3–10 — Diseño relacional ✅ **COMPLETO**

### 5.3 Scripts SQL ✅ **COMPLETO**

### 5.4 Modelo Java nuevo (Fase 1) ✅ **COMPLETO**
- [x] 26 clases dominio (sin paquete, default package)
- [x] Validación cantidades + cálculo importe según modalidad (demo `DemoValidacionProductos`)
- [x] Mantener CSV/JSON funcionando (interfaces existentes intactas)
- [x] Clases no abren conexiones ni ejecutan SQL (Fase 2)

### 5.5 Entregables documentación
- [ ] `README.md` técnico (requisitos, conexión JDBC sin credenciales, orden ejecución, demo Java)
- [ ] `AGENTS.md` (info para agentes/IA) — **existe, actualizar si necesario**
- [ ] `AUDITORIA_IA.odt` (3 intervenciones: 1 diseño, 1 comprobación, 1 libre)
- [ ] Diccionario de datos + lista reglas (garantizada/pendiente) — **parcial en justificaciones.md**

---

## 6. Checklist DEBATES — **TODOS RESUELTOS**

| # | Tema | Decisión | Estado |
|---|------|----------|--------|
| **6.1** | UNIQUE parcial `asignacion_funcion` | **B** — No añadir (validación solapes en Java/fase 2) | ✅ |
| **6.2** | Tipo `nivel_autorizacion` | **B** — `VARCHAR(20)` 'basico'/'avanzado'/'total' + CHECK | ✅ |
| **6.3** | CHECK `supervisor_id <> id` | **A** — Sí en BD (auto-supervisión directa) | ✅ |
| **6.4** | `texto_pie` nullable | **A** — NULL (semántica: no hay texto vs vacío) | ✅ |
| **6.5** | Referencia ticket formato | **A** — `serie + '-' + número` VARCHAR(31) | ✅ |
| **6.6** | Modelo Java: herencia `Producto` | **A** — Abstracto + `ProductoEnvasado`/`ProductoGranel` (polimorfismo) | ✅ |
| **6.7** | Migración paquete Java | **B** — Mantener default package (no tocar CSV/JSON) | ✅ |

---

## 7. Próximo paso inmediato

**Fase 1 completa a nivel de dominio y BD.** Pendientes solo documentación:

1. **`README.md` técnico** — requisitos, configuración conexión JDBC (sin credenciales), orden ejecución scripts, cómo compilar/ejecutar demo Java
2. **`AUDITORIA_IA.odt`** — 3 intervenciones documentadas
3. **Diccionario de datos + lista reglas** — separar de `justificaciones.md` si se requiere documento aparte
4. **Probar `01_esquema.sql` + `02_triggers.sql` + `03_datos.sql` en MySQL real** (verificar que todo carga sin errores)
5. **Regenerar graphify:** `graphify update .` (tras nuevos `.java` en `src/`)

---

## 8. Notas de continuidad

- **No tocar** `Caso_practico_Gasolinera_MySQL_Fase_1.md` ni `justificaciones.md` (fuentes de verdad)
- **No borrar** `GestionFicherosCSV.java` ni `datos/` — requisito: "conservar funcionalidades anteriores"
- **Probar** scripts SQL en MySQL real antes de siguiente fase
- **Graphify** se regenera: `graphify update .` tras cambios en `src/`
- **Commit base** `96e7fec` = Fase 1 bloque 2 completo
- **Fase 2** = DAOs, JDBC, persistencia MySQL, transacciones, controles reglas pendientes