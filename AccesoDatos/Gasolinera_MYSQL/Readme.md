# Gasolinera MySQL - Fase 1: Diseño Relacional y Modelo Java

## 1. Requisitos del Proyecto

**Módulo:** Acceso a Datos — 2º DAM  
**Centro:** IES Luis Braille  
**Curso:** 2026-2027  
**Enunciado:** `docs/Caso_practico_Gasolinera_MySQL_Fase_1.md`

### Objetivo Fase 1
- Diseño relacional completo (26 tablas, bloques 1–10)
- Modelo de dominio Java (≥15 clases, aquí 26) con validación polimórfica
- Trigger obligatorio de historial de precios en MySQL
- Scripts SQL de creación, triggers, datos de ejemplo y comprobaciones
- Conservar funcionalidades CSV/JSON heredadas

---

## 2. Estructura del Proyecto

```
Gasolinera_MYSQL/
├── docs/
│   ├── context.md                   # Estado real del proyecto (source of truth)
│   ├── agents.md                    # Instrucciones para IA/agentes
│   ├── justificaciones.md           # Decisiones de diseño documentadas
│   ├── DICCIONARIO_DATOS_REGLAS.md      # Diccionario 26 tablas + reglas negocio
│   ├── AUDITORIA_IA.odt             # 3 intervenciones IA en ODT (entregable #9)
│   └── Caso_practico_Gasolinera_MySQL_Fase_1.md  # Enunciado original (NO TOCAR)
├── sql/
│   ├── 01_esquema.sql                      # 26 tablas (bloques 1–10)
│   ├── 02_triggers.sql                     # Trigger historial_precio + opcionales
│   ├── 03_datos.sql                        # Datos ejemplo (≥5/tabla, 11 líneas venta)
│   └── 04_comprobaciones.sql               # Pruebas trigger, errores, reglas pendientes
├── src/
│   ├── Main.java                           # Heredado CSV/JSON
│   ├── Clientes.java                       # Heredado
│   ├── PagosRepostaje.java                 # Heredado
│   ├── InterfazFicheros.java               # Heredado
│   ├── GestionFicherosJSON.java            # Heredado (activa)
│   ├── GestionFicherosCSV.java             # Heredado (legacy)
│   ├── GestionClientes.java                # Heredado
│   ├── GestionPagos.java                   # Heredado
│   ├── Menu.java                           # Heredado
│   ├── MigrarCSVToJson.java                # Heredado
│   │
│   ├── TipoCombustible.java                # Dominio nuevo
│   ├── TipoFuncion.java
│   ├── Estacion.java
│   ├── ConfigFacturacion.java
│   ├── Surtidor.java
│   ├── Empleado.java
│   ├── AsignacionFuncion.java
│   ├── FuncionCajero.java
│   ├── FuncionExpendedor.java
│   ├── FuncionResponsableTienda.java
│   ├── FuncionJefeEstacion.java
│   ├── Cliente.java
│   ├── TarjetaFidelizacion.java
│   ├── Producto.java                       # Abstracto
│   ├── ProductoEnvasado.java
│   ├── ProductoGranel.java
│   ├── Proveedor.java
│   ├── Suministro.java
│   ├── Campaña.java
│   ├── InscripcionCampaña.java
│   ├── Venta.java
│   ├── LineaVenta.java
│   ├── PagoTienda.java
│   ├── Devolucion.java
│   ├── Incidencia.java
│   ├── HistorialPrecio.java
│   └── DemoValidacionProductos.java        # Demo §157
├── datos/                                  # CSV originales
├── datosJSON/                              # JSON migrado
├── graphify-out/                           # Análisis dependencias
└── Gasolinera2.iml
```

---

## 3. Configuración de Conexión JDBC (sin credenciales)

### Parámetros de conexión
```properties
# jdbc.properties
db.url=jdbc:mysql://localhost:3306/gasolinera?serverTimezone=UTC
db.user=tu_usuario
db.password=tu_password
db.driver=com.mysql.cj.jdbc.Driver
```

### En código Java (Fase 2)
```java
// Ejemplo de configuración sin hardcodear credenciales
String url = System.getenv("DB_URL");      // jdbc:mysql://localhost:3306/gasolinera
String user = System.getenv("DB_USER");
String pass = System.getenv("DB_PASS");
Connection conn = DriverManager.getConnection(url, user, pass);
```
---

## 4. Orden de Ejecución de Scripts SQL

Ejecutar en MySQL **en este orden exacto** sobre una base de datos vacía:

```bash
# 1. Esquema completo (26 tablas)
mysql -u root -p < sql/01_esquema.sql

# 2. Triggers (historial_precio obligatorio)
mysql -u root -p < sql/02_triggers.sql

# 3. Datos de ejemplo
mysql -u root -p < sql/03_datos.sql

# 4. Comprobaciones (opcional, tras los 3 anteriores)
mysql -u root -p < sql/04_comprobaciones.sql
```

---

## 5. Compilación y Ejecución del Proyecto Java

### Requisitos
- **Java 21** (mínimo)
- **MySQL 8.0+** (para scripts SQL)
- **IntelliJ IDEA** (recomendado) o terminal

### Compilar (sin ensuciar `src/`)
```bash
cd Gasolinera_MYSQL
javac -d out src/*.java
```

### Ejecutar Demo Validación Productos 
```bash
java -cp out DemoValidacionProductos
```

**Salida esperada:** Demostración de validación polimórfica:
- Productos envasados: solo cantidades enteras positivas
- Productos granel: decimales respetando `precisionPesada`
- Cálculo importe con redondeo 2 decimales
- Excepciones en casos inválidos

### Ejecutar Menú CSV/JSON Heredado
```bash
java -cp out Main
```
- Migración automática CSV→JSON si no existe `datosJSON/`
- Menú interactivo: alta cliente, listar, buscar, pago, listar pagos, salir
---

## 6. Modelo de Dominio Java (26 Clases)

### Jerarquía Producto (Polimorfismo clave)
```
Producto (abstract)
├── validarCantidad(double) → boolean
├── calcularImporte(double) → double
│
├── ProductoEnvasado
│   └── formatoEnvase, valida ENTERO > 0
│
└── ProductoGranel
    └── precisionPesada, valida DECIMALES ≤ precisión
```

### Principales Entidades
| Clase | Tabla BD | Responsabilidad |
|---|---|---|
| `Estacion` | `estacion` | Código, nombre, dirección, teléfono, fecha apertura |
| `ConfigFacturacion` | `configuracion_facturacion` | Serie tickets, siguiente número, texto pie (1:1 estación) |
| `Surtidor` | `surtidor` | Código equipo, nº visible, tipo combustible, estado |
| `Empleado` | `empleado` | Número interno, documento, nombre, contacto, supervisor recursivo |
| `AsignacionFuncion` | `asignacion_funcion` | Periodos función (inicio/fin), método `solapaCon()` |
| `Cliente` | `cliente` | Código, nombre, teléfono/email opcionales |
| `TarjetaFidelizacion` | `tarjeta_fidelizacion` | Número único, cliente opcional, fechas emisión/asignación |
| `Venta` | `venta` | Referencia ticket única global, estado cobro (pendiente/parcial/pagado) |
| `LineaVenta` | `linea_venta` | Snapshot precio_unitario + importe (no recalcula) |
| `PagoTienda` | `pago_tienda` | Multipago por venta (efectivo/tarjeta/otro) |
| `Devolucion` | `devolucion` | Por línea_venta, importe desde precio original, apta_reventa |
| `Incidencia` | `incidencia` | Referencia única, responsable nullable, estado |

### Convenciones Código (heredadas + nuevas)
- `implements Comparable<T>` con `compareTo` (orden natural negocio)
- `ultimoId(LinkedList<T>)` para IDs autoincrementales en memoria
- `LinkedList<T>` siempre (nunca `ArrayList`)
- Atributos `private` + getters/setters + constructor completo
- `toString()` tabulado para consola
- Sin `Optional`, `var`, `record`, `sealed`, librerías externas

---

## 7. Decisiones de Diseño Clave (Resumen)

| Tema                        | Decisión                                  |
| --------------------------- | ----------------------------------------- |
| PK todas las tablas         | `INT UNSIGNED AUTO_INCREMENT`             |
| FK                          | `ON DELETE/UPDATE RESTRICT`               |
| Producto modalidades        | Herencia abstracta + polimorfismo         |
| Validación cantidad         | Polimórfica (`validarCantidad()`)         |
| Precio en línea_venta       | Snapshot (`precio_unitario`, `importe`)   |
| Referencia ticket           | `serie-número` VARCHAR(31) UNIQUE         |
| Historial precios           | Trigger BD `AFTER UPDATE`                 |
| UNIQUE parcial asignaciones | **NO** (opción B)                         |
| Nivel autorización          | `VARCHAR(20)` 'basico'/'avanzado'/'total' |
| Supervisión auto-check      | `CHECK (supervisor_id <> id)`             |
| Paquete Java                | Default package (Fase 1)                  |

---

## 8. Reglas Pendientes (Fase 2)

| Regla | Tratamiento Fase 2 |
|---|---|
| Estación sin ficha | Transacción conjunta INSERT ambas |
| Estación sin surtidores / no retirar último | Trigger BEFORE DELETE + validación alta |
| Periodos solapados misma función | Trigger BEFORE INSERT/UPDATE comparando rangos |
| Coherencia `tipo_funcion_id` vs tabla específica | Trigger AFTER INSERT/UPDATE verificando |
| Ciclos supervisión indirectos | Validación Java: recorrido grafo |
| Devolución acumulada > original | Trigger BEFORE INSERT sumando previas + redondeo |
| Proveedor/Producto sin acuerdos | Transacción conjunta alta + validación borrado |
| Suma pagos = total venta | Trigger AFTER en `pago_tienda` actualizando `estado_cobro` |

---

## 9. Documentación Adicional

- `docs/context.md` — Estado real completo con checklists
- `docs/agents.md` — Instrucciones para agentes/IA
- `docs/justificaciones.md` — Decisiones detalladas (§1–§30)
- `docs/Caso_practico_Gasolinera_MySQL_Fase_1.md` — Enunciado original
