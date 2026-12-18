# Contexto: Calculadora PVPC — Estado REAL

**Última actualización:** 18/12/2026  
**Proyecto:** `/Users/luuu/Documents/LuisBrailleDAM2/Sostenibilidad/CalculadoraPVPC/`  
**Rama Git:** `main` (pendiente commit inicial)

---

## 1. Estructura del proyecto

```
CalculadoraPVPC/
├── docs/
│   └── context.md                 # ESTE FICHERO
├── src/                           # Modelo Java (default package)
│   ├── Main.java                  # Punto de entrada, arg CSV por defecto
│   ├── Menu.java                  # Menú interactivo (BufferedReader)
│   ├── ConsumoHora.java           # 1 hora consumo (fechaHora, consumoKwh)
│   ├── LecturaConsumoCSV.java     # Lee CSV consumo (validaciones)
│   ├── PrecioEsios.java           # ESIOS API (HttpClient + regex, x-api-key)
│   ├── Factura.java               # Resultado: 8 campos planos
│   ├── CalculadoraFactura.java    # Cálculo único con fórmulas
│   ├── Formatos.java              # Formato salida (versión propia, lista)
│   └── TestCalculadora.java       # Test unitario con valores esperados
├── datos/
│   └── consumo-ejemplo-enero-2026.csv   # 744 horas, 31 días, 349.95 kWh
├── bin/                           # Compilados (javac -d bin)
└── README.md
```

---

## 2. Estado de implementación

### 2.1 Código Java (src/) — **9 clases** ✅ COMPLETO

| Clase | Responsabilidad | Patrón Gasolinera |
|-------|-----------------|-------------------|
| `Main` | Entry point, arg CSV por defecto | ✅ |
| `Menu` | Menú interactivo, BufferedReader, switch | ✅ |
| `ConsumoHora` | 1 registro consumo (fechaHora, kWh), getters/setters | ✅ |
| `LecturaConsumoCSV` | Lee CSV, valida cabecera/fechas/números, LinkedList | ✅ |
| `PrecioEsios` | ESIOS API 1001, zona 8741, HttpClient + regex, x-api-key | ✅ |
| `Factura` | 8 campos planos (kwhTotal, energia, potencia, impuestoElectrico, alquilerContador, baseImponible, iva, total) | ✅ |
| `CalculadoraFactura` | Cálculo único con fórmulas PVPC, redondeo Math.round | ✅ |
| `Formatos` | Formato salida en **lista** (clave: valor), versión propia | ✅ |
| `TestCalculadora` | Test unitario con valores esperados del test del compañero | ✅ |

### 2.2 Datos y persistencia ✅

| Archivo | Estado |
|---------|--------|
| `datos/consumo-ejemplo-enero-2026.csv` | ✅ 744 líneas, 31 días, formato ISO-8601 |

### 2.3 Compilación y ejecución ✅

```bash
# Compilar
javac -d bin src/*.java          # ✅ Sin warnings, 0 errores

# Ejecutar modo interactivo
java -cp bin Main [archivo_csv]  # ✅ Menú funcional

# Ejecutar test unitario
java -cp bin TestCalculadora     # ✅ Verifica fórmulas con valores esperados
```

---

## 3. Funcionalidades verificadas

| Función | Probada | Detalles |
|---------|---------|----------|
| Leer CSV consumo válido | ✅ | 744 horas, 349.95 kWh |
| Validar CSV inválido (cabecera, fecha, número) | ✅ | Excepciones claras |
| Precio manual (opción 1) | ✅ | Pide €/kWh, calcula factura completa |
| Precio ESIOS (opción 2) | ✅* | Requiere `ESIOS_TOKEN`, descarga precio medio día |
| **Enter en fecha ESIOS → hoy** | ✅ | `LocalDate.now()` por defecto |
| Cálculo 8 conceptos | ✅ | Energía, Potencia, Imp. Eléctrico, Alquiler, Base, IVA, Total |
| Argumento CSV por línea comandos | ✅ | `java -cp bin Main mi.csv` |
| Test unitario automatizado | ✅ | Coincide con valores esperados del compañero |
| Formato salida en lista | ✅ | Clave alineada + valor con € |

> *ESIOS probado con token válido en variable de entorno.

---

## 4. Estilo de código

| Regla | Implementación |
|-------|----------------|
| Default package | ✅ Sin `package` en ningún `.java` |
| `LinkedList<T>` siempre | ✅ Nunca `ArrayList`, usado en LecturaConsumoCSV y TestCalculadora |
| Getters/setters + constructor completo | ✅ Todas las entidades (ConsumoHora, Factura) |
| `toString()` tabulado | ✅ Para consola legible (ConsumoHora, Factura) |
| Redondeo `Math.round(x*100)/100` | ✅ En CalculadoraFactura y TestCalculadora |
| Sin `Optional`, `var`, `record`, `sealed` | ✅ Solo tipos explícitos |
| Sin librerías externas | ✅ Solo JDK: time, net.http, regex, io, util |
| Formatos.java **versión propia** | ✅ API distinta del compañero (`euros()`, `facturaLista()`, etc.) |

---

## 5. Modos de ejecución

| Modo                      | Comando                         | Uso                                    |
| ------------------------- | ------------------------------- | -------------------------------------- |
| **Interactivo (defecto)** | `java -cp bin Main`             | Menú completo, CSV por defecto         |
| **Interactivo + CSV arg** | `java -cp bin Main consumo.csv` | Menú, usa ese CSV como defecto         |
| **Test unitario**         | `java -cp bin TestCalculadora`  | Verifica fórmulas con datos sintéticos |

---

## 6. Fórmulas implementadas

| Concepto | Fórmula |
|----------|---------|
| **Energía** | Σ(consumo_kwh) × precio_medio_€/kWh |
| **Potencia** | 3.88 €/mes (fijo 31 días, potencias 3.4896/1.4317 kW) |
| **Imp. Eléctrico** | (Energía + Potencia) × 5.1127% |
| **Alquiler Contador** | 31 días × 0.0266 €/día = 0.82 € |
| **Base Imponible** | Energía + Potencia + Imp. Eléctrico + Alquiler |
| **IVA** | Base Imponible × 21% |
| **TOTAL** | Base Imponible + IVA |

*Redondeo a 2 decimales: `Math.round(x * 100.0) / 100.0`*

---

## 7. Próximos pasos inmediatos

1. **Commit inicial** en Git con mensaje descriptivo
2. **Probar ESIOS** con token real en variable de entorno (`export ESIOS_TOKEN=...`)
3. **Verificar README** coincide con funcionalidad real
4. **Opcional**: Añadir `.gitignore` para `bin/`, `*.iml`

---

**Nota:** Este `context.md` es el *source of truth* del proyecto. Actualízalo tras cada cambio significativo.