# Diccionario de Datos y Lista de Reglas — Gasolinera MySQL Fase 1

---

## 1. Diccionario de Datos (26 Tablas)

### 1.1 Bloque 1: Estaciones y Surtidores

#### `estacion`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| codigo | VARCHAR(20) | UNIQUE | NO | | Código interno único empresa |
| nombre_comercial | VARCHAR(100) | | NO | | Nombre público |
| direccion | VARCHAR(200) | | NO | | Dirección completa |
| telefono | VARCHAR(20) | | NO | | Teléfono (texto, conserva prefijo) |
| fecha_apertura | DATE | | NO | | Fecha puesta en servicio |

#### `tipo_combustible`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| nombre | VARCHAR(50) | UNIQUE | NO | | Nombre combustible (Gasolina 95, Diésel, etc.) |

#### `configuracion_facturacion`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| codigo_configuracion | VARCHAR(20) | UNIQUE | NO | | Código único ficha (soporte) |
| serie_tickets | VARCHAR(20) | | NO | | Serie tickets (ej: A, B, S) |
| siguiente_numero | INT UNSIGNED | | NO | 1 | Próximo número ticket |
| texto_pie | VARCHAR(255) | | YES | NULL | Texto pie justificantes (opcional) |
| estacion_id | INT UNSIGNED | FK, UNIQUE | NO | | Estación (1:1 obligatoria) |

#### `surtidor`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| codigo_equipo | VARCHAR(20) | UNIQUE | NO | | Código único equipo empresa |
| numero_visible | SMALLINT UNSIGNED | | NO | | Número visible en estación |
| tipo_combustible_id | INT UNSIGNED | FK | NO | | Tipo combustible (catálogo) |
| estado_servicio | ENUM | | NO | 'no disponible' | disponible / no disponible / averiado |
| estacion_id | INT UNSIGNED | FK | NO | | Estación (N:1) |

---

### 1.2 Bloque 2: Personal

#### `empleado`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| numero_interno | VARCHAR(20) | UNIQUE | NO | | Número interno único |
| documento_identidad | VARCHAR(20) | UNIQUE | NO | | DNI/NIE/Pasaporte (deducción: único) |
| nombre | VARCHAR(100) | | NO | | Nombre completo |
| telefono | VARCHAR(20) | | NO | | Teléfono contacto |
| email | VARCHAR(100) | UNIQUE | NO | | Email individual (único) |
| fecha_incorporacion | DATE | | NO | | Fecha alta empresa |
| estacion_id | INT UNSIGNED | FK | NO | | Estación adscripción (N:1) |
| supervisor_id | INT UNSIGNED | FK (auto) | YES | NULL | Supervisor (0:1, recursivo) |

#### `tipo_funcion`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| nombre | VARCHAR(50) | UNIQUE | NO | | cajero, expendedor, responsable_tienda, jefe_estacion |

#### `asignacion_funcion`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| empleado_id | INT UNSIGNED | FK | NO | | Empleado |
| tipo_funcion_id | INT UNSIGNED | FK | NO | | Tipo función (duplicado a propósito) |
| fecha_inicio | DATE | | NO | | Inicio periodo |
| fecha_fin | DATE | | YES | NULL | Fin periodo (NULL = activo) |

#### `funcion_cajero`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| asignacion_funcion_id | INT UNSIGNED | FK, UNIQUE | NO | | Periodo asignación (1:1) |
| limite_devoluciones | DECIMAL(10,2) UNSIGNED | | NO | | Límite € devoluciones autorizadas |

#### `funcion_expendedor`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| asignacion_funcion_id | INT UNSIGNED | FK, UNIQUE | NO | | Periodo asignación |
| numero_acreditacion | VARCHAR(50) | | NO | | Número acreditación combustibles |
| caducidad_acreditacion | DATE | | NO | | Fecha caducidad acreditación |

#### `funcion_responsable_tienda`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| asignacion_funcion_id | INT UNSIGNED | FK, UNIQUE | NO | | Periodo asignación |
| presupuesto_compras | DECIMAL(12,2) UNSIGNED | | NO | | Presupuesto € autorizado compras |

#### `funcion_jefe_estacion`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| asignacion_funcion_id | INT UNSIGNED | FK, UNIQUE | NO | | Periodo asignación |
| nivel_autorizacion | VARCHAR(20) | | NO | | basico / avanzado / total (+ CHECK) |

---

### 1.3 Bloque 3: Clientes y Tarjetas

#### `cliente`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| codigo | VARCHAR(20) | UNIQUE | NO | | Código único negocio |
| nombre | VARCHAR(100) | | NO | | Nombre |
| telefono | VARCHAR(20) | | YES | NULL | Teléfono (opcional) |
| email | VARCHAR(100) | | YES | NULL | Email (opcional) |

#### `tarjeta_fidelizacion`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| numero_tarjeta | VARCHAR(30) | UNIQUE | NO | | Número único tarjeta |
| fecha_emision | DATE | | NO | | Fecha emisión lote |
| cliente_id | INT UNSIGNED | FK, UNIQUE | YES | NULL | Titular (NULL = sin asignar) |
| fecha_asignacion | DATE | | YES | NULL | Fecha entrega a cliente |

---

### 1.4 Bloque 4: Productos

#### `producto`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| referencia_comercial | VARCHAR(30) | UNIQUE | NO | | Referencia única catálogo |
| descripcion | VARCHAR(200) | | NO | | Descripción |
| precio_venta | DECIMAL(10,2) UNSIGNED | | NO | | Precio > 0 (CHECK) |
| modalidad | ENUM | | NO | | envasado / granel |
| estado_comercializacion | ENUM | | NO | 'activo' | activo / retirado |

#### `producto_envasado`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| producto_id | INT UNSIGNED | FK, UNIQUE | NO | | Producto padre (1:1) |
| formato_envase | VARCHAR(50) | | NO | | Formato (ej: Bolsa 250g) |

#### `producto_granel`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| producto_id | INT UNSIGNED | FK, UNIQUE | NO | | Producto padre (1:1) |
| precision_pesada | TINYINT UNSIGNED | | NO | | Decimales permitidos (2=0.01kg, 3=0.001kg) |

---

### 1.5 Bloque 5: Proveedores

#### `proveedor`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| codigo_interno | VARCHAR(20) | UNIQUE | NO | | Código interno único |
| identificacion_fiscal | VARCHAR(20) | UNIQUE | NO | | NIF/CIF único |
| razon_social | VARCHAR(150) | | NO | | Razón social |
| telefono | VARCHAR(20) | | YES | NULL | Teléfono |
| email | VARCHAR(100) | | YES | NULL | Email |

#### `suministro`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| proveedor_id | INT UNSIGNED | FK | NO | | Proveedor |
| producto_id | INT UNSIGNED | FK | NO | | Producto |
| referencia_proveedor | VARCHAR(50) | | NO | | Ref. que usa el proveedor |
| precio_compra | DECIMAL(10,2) UNSIGNED | | NO | | Precio compra > 0 (CHECK) |
| plazo_entrega_dias | SMALLINT UNSIGNED | | NO | 0 | Plazo habitual días |

---

### 1.6 Bloque 6: Campañas

#### `campaña`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| codigo | VARCHAR(20) | UNIQUE | NO | | Código único |
| nombre | VARCHAR(100) | | NO | | Nombre |
| descripcion | VARCHAR(500) | | YES | NULL | Descripción |
| fecha_inicio | DATE | | NO | | Inicio vigencia |
| fecha_fin | DATE | | NO | | Fin vigencia (CHECK fin >= inicio) |

#### `inscripcion_campaña`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| cliente_id | INT UNSIGNED | FK | NO | | Cliente |
| campaña_id | INT UNSIGNED | FK | NO | | Campaña |
| fecha_inscripcion | DATE | | NO | | Fecha inscripción |

---

### 1.7 Bloque 7: Ventas y Pagos

#### `venta`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| referencia_ticket | VARCHAR(31) | UNIQUE | NO | | Serie-número (ej: A-0001) |
| estacion_id | INT UNSIGNED | FK | NO | | Estación |
| empleado_id | INT UNSIGNED | FK | NO | | Empleado que registra |
| cliente_id | INT UNSIGNED | FK | YES | NULL | Cliente (NULL = anónima) |
| fecha_hora | DATETIME | | NO | | Timestamp venta |
| estado_cobro | ENUM | | NO | 'pendiente' | pendiente / parcial / pagado |

#### `linea_venta`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| venta_id | INT UNSIGNED | FK | NO | | Venta padre |
| numero_orden | SMALLINT UNSIGNED | | NO | | Orden en ticket (UNIQUE por venta) |
| producto_id | INT UNSIGNED | FK | NO | | Producto |
| cantidad | DECIMAL(10,3) UNSIGNED | | NO | | Cantidad vendida (>0 CHECK) |
| precio_unitario | DECIMAL(10,2) UNSIGNED | | NO | | Precio real aplicado (snapshot) |
| importe | DECIMAL(10,2) UNSIGNED | | NO | | cantidad * precio_unitario (redondeado) |

#### `pago_tienda`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| venta_id | INT UNSIGNED | FK | NO | | Venta |
| importe | DECIMAL(10,2) UNSIGNED | | NO | | Importe pago (>0 CHECK) |
| fecha_hora | DATETIME | | NO | | Timestamp pago |
| medio_pago | ENUM | | NO | | efectivo / tarjeta / otro |

---

### 1.8 Bloque 8: Devoluciones

#### `devolucion`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| linea_venta_id | INT UNSIGNED | FK | NO | | Línea venta original |
| cantidad | DECIMAL(10,3) UNSIGNED | | NO | | Cantidad devuelta (>0 CHECK) |
| motivo | VARCHAR(255) | | NO | | Motivo devolución |
| fecha_hora | DATETIME | | NO | | Timestamp |
| empleado_id | INT UNSIGNED | FK | NO | | Empleado que acepta |
| importe_reintegrado | DECIMAL(10,2) UNSIGNED | | NO | | Importe reintegrado (>0 CHECK) |
| apta_reventa | BOOLEAN | | NO | FALSE | Apta para volver a vender |

---

### 1.9 Bloque 9: Incidencias

#### `incidencia`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| referencia_unica | VARCHAR(30) | UNIQUE | NO | | Referencia única global |
| estacion_id | INT UNSIGNED | FK | NO | | Estación |
| descripcion | VARCHAR(500) | | NO | | Descripción |
| fecha_hora_apertura | DATETIME | | NO | | Apertura |
| estado | ENUM | | NO | 'abierta' | abierta / en_proceso / cerrada |
| empleado_responsable_id | INT UNSIGNED | FK | YES | NULL | Responsable actual (nullable) |

---

### 1.10 Bloque 10: Historial Precios

#### `historial_precio`
| Columna | Tipo | PK/FK | Null | Default | Descripción |
|---|---|---|---|---|---|
| id | INT UNSIGNED | PK | NO | AUTO_INCREMENT | Identidad técnica |
| producto_id | INT UNSIGNED | FK | NO | | Producto |
| precio_anterior | DECIMAL(10,2) UNSIGNED | | NO | | Precio antes del cambio |
| precio_nuevo | DECIMAL(10,2) UNSIGNED | | NO | | Precio después del cambio |
| fecha_hora_cambio | DATETIME | | NO | | Timestamp cambio |

---

## 2. Lista de Reglas de Negocio

### 2.1 Clasificación por Garantía

| Código  | Regla                                                                                                                   | Garantizada por             |
| ------- | ----------------------------------------------------------------------------------------------------------------------- | --------------------------- |
| **R01** | PK autoincremental en todas las tablas                                                                                  | BD (DDL)                    |
| **R02** | Códigos negocio únicos (estación, config, surtidor, cliente, tarjeta, producto, proveedor, campaña, ticket, incidencia) | BD (UNIQUE)                 |
| **R03** | FK integridad referencial (RESTRICT)                                                                                    | BD (FK)                     |
| **R04** | Precio venta > 0                                                                                                        | BD (CHECK)                  |
| **R05** | Precio compra > 0                                                                                                       | BD (CHECK)                  |
| **R06** | Cantidad línea venta > 0                                                                                                | BD (CHECK)                  |
| **R07** | Importe línea/pago/devolución > 0                                                                                       | BD (CHECK)                  |
| **R08** | Fecha fin campaña >= fecha inicio                                                                                       | BD (CHECK)                  |
| **R09** | Nivel autorización ∈ {basico,avanzado,total}                                                                            | BD (CHECK)                  |
| **R10** | No auto-supervisión (supervisor_id <> id)                                                                               | BD (CHECK)                  |
| **R11** | Tarjeta 1:1 opcional con cliente                                                                                        | BD (FK + UNIQUE cliente_id) |
| **R12** | Suministro único proveedor+producto                                                                                     | BD (UNIQUE compuesto)       |
| **R13** | Inscripción única cliente+campaña                                                                                       | BD (UNIQUE compuesto)       |
| **R14** | Línea venta único numero_orden por venta                                                                                | BD (UNIQUE compuesto)       |
| **R15** | Función específica 1:1 con asignación                                                                                   | BD (FK UNIQUE)              |
| **R16** | Nº visible único por estación                                                                                           | BD (UNIQUE compuesto)       |
| **R17** | Ficha facturación 1:1 estación                                                                                          | BD (FK UNIQUE + NOT NULL)   |

---

### 2.2 Reglas Pendientes (Fase 2) — No Garantizadas Solo por BD

| Código | Regla | Tablas | Tratamiento Fase 2 |
|---|---|---|---|
| **P01** | Estación siempre con ficha (no huérfana) | `estacion`, `configuracion_facturacion` | Transacción conjunta INSERT ambas |
| **P02** | Estación con ≥1 surtidor / no borrar último | `estacion`, `surtidor` | Trigger BEFORE DELETE surtidor + validación alta |
| **P03** | No periodos solapados misma función mismo empleado | `asignacion_funcion` | Trigger BEFORE INSERT/UPDATE comparando rangos |
| **P04** | Coherencia `tipo_funcion_id` vs tabla específica | `asignacion_funcion` + 4 específicas | Trigger AFTER INSERT/UPDATE verificando coincidencia |
| **P05** | No ciclos supervisión (A→B→C→A) | `empleado.supervisor_id` | Validación Java: recorrido grafo detectando visitados |
| **P06** | Devolución acumulada ≤ cantidad original línea | `devolucion`, `linea_venta` | Trigger BEFORE INSERT sumando previas + redondeo seguro |
| **P07** | Proveedor con ≥1 suministro / no borrar último | `proveedor`, `suministro` | Transacción conjunta alta + validación antes borrar |
| **P08** | Producto con ≥1 suministro / no borrar último | `producto`, `suministro` | Transacción conjunta alta + validación antes borrar |
| **P09** | Suma pagos = total venta (estado_cobro consistente) | `venta`, `pago_tienda` | Trigger AFTER INSERT/UPDATE/DELETE en pago_tienda |
| **P10** | Venta con ≥1 línea | `venta`, `linea_venta` | Validación Java antes confirmar venta |

---

### 2.3 Reglas de Validación Java (Fase 1 Demo)

| Código  | Regla                                             | Clase/Método                                |
| ------- | ------------------------------------------------- | ------------------------------------------- |
| **J01** | Envase: cantidad entero positivo                  | `ProductoEnvasado.validarCantidad()`        |
| **J02** | Granel: cantidad respeta precisionPesada          | `ProductoGranel.validarCantidad()`          |
| **J03** | Importe = cantidad * precio (redondeo 2 dec)      | `Producto.calcularImporte()`                |
| **J04** | Polimorfismo: ticket usa List<Producto>           | `DemoValidacionProductos`                   |
| **J05** | Excepción si cantidad inválida en calcularImporte | `ProductoEnvasado/Granel.calcularImporte()` |
| **J06** | Producto retirado no venta normal                 | `Producto.estaActivo()`                     |

---

### 2.4 Reglas de Trigger (BD)

| Código | Trigger | Evento | Condición | Acción |
|---|---|---|---|---|
| **T01** | `trg_producto_historial_precio` | AFTER UPDATE ON producto | `NEW.precio_venta <> OLD.precio_venta` | INSERT historial_precio |
| **T02** | (Opcional) Stock devolución | AFTER INSERT ON devolucion | `NEW.apta_reventa = TRUE` | INSERT movimiento_stock |
| **T03** | (Opcional) Bloqueo línea pagada | BEFORE UPDATE/DELETE ON linea_venta | `venta.estado_cobro = 'pagado'` | SIGNAL ERROR |

---

## 3. Correspondencia Java ↔ BD (Fase 1)

| Clase Java                 | Tabla BD                     | Notas                                   |
| -------------------------- | ---------------------------- | --------------------------------------- |
| `TipoCombustible`          | `tipo_combustible`           | Catálogo                                |
| `TipoFuncion`              | `tipo_funcion`               | Catálogo                                |
| `Estacion`                 | `estacion`                   |                                         |
| `ConfigFacturacion`        | `configuracion_facturacion`  |                                         |
| `Surtidor`                 | `surtidor`                   |                                         |
| `Empleado`                 | `empleado`                   | `supervisor_id` recursivo               |
| `AsignacionFuncion`        | `asignacion_funcion`         | `solapaCon()` en Java                   |
| `FuncionCajero`            | `funcion_cajero`             |                                         |
| `FuncionExpendedor`        | `funcion_expendedor`         | `acreditacionVigente()`                 |
| `FuncionResponsableTienda` | `funcion_responsable_tienda` |                                         |
| `FuncionJefeEstacion`      | `funcion_jefe_estacion`      | `getNivelOrdinal()`, `puedeAutorizar()` |
| `Cliente`                  | `cliente`                    | telefono/email nullable                 |
| `TarjetaFidelizacion`      | `tarjeta_fidelizacion`       | cliente_id nullable+UNIQUE              |
| `Producto` (abstract)      | `producto`                   | Polimorfismo                            |
| `ProductoEnvasado`         | `producto_envasado`          | Herencia 1:1                            |
| `ProductoGranel`           | `producto_granel`            | Herencia 1:1                            |
| `Proveedor`                | `proveedor`                  |                                         |
| `Suministro`               | `suministro`                 |                                         |
| `Campaña`                  | `campaña`                    | `fechasValidas()`, `estaVigente()`      |
| `InscripcionCampaña`       | `inscripcion_campaña`        |                                         |
| `Venta`                    | `venta`                      | `esAnonima()`, `estaPagada()`           |
| `LineaVenta`               | `linea_venta`                | Snapshot precio                         |
| `PagoTienda`               | `pago_tienda`                | Multipago                               |
| `Devolucion`               | `devolucion`                 | Importe desde precio original           |
| `Incidencia`               | `incidencia`                 | Responsable nullable                    |
| `HistorialPrecio`          | `historial_precio`           | Solo BD (trigger)                       |
