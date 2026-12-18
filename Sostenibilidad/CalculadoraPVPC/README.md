# Calculadora PVPC - Factura de la Luz

Calculadora de consola en Java que estima la factura mensual de la luz con tarifa PVPC e IVA incluido.

---

## Qué hace

1. **Lee un CSV de consumo horario** (formato `fecha_hora,consumo_kwh`, ISO-8601)
2. **Obtiene precios PVPC** de dos formas:
   - Manual: introduces un precio medio EUR/kWh
   - ESIOS: descarga precios hora a hora de la API de Red Eléctrica (indicador 1001, zona Península)
3. **Calcula la factura completa** desglosada:
   - Energía (kWh total × precio €/kWh)
   - Potencia (término fijo mensual)
   - Impuesto Eléctrico ((Energía+Potencia) × 5.1127%)
   - Alquiler Contador (días × 0.0266 €/día)
   - IVA (Base imponible × 21%)
   - **TOTAL A PAGAR**
4. **Menú interactivo** para usar todo paso a paso

---

## Estructura del proyecto

```
CalculadoraPVPC/
├── src/                           # Código fuente (default package)
│   ├── Main.java                  # Punto de entrada
│   ├── Menu.java                  # Menú interactivo (BufferedReader)
│   ├── ConsumoHora.java           # 1 hora consumo (fecha, kWh)
│   ├── LecturaConsumoCSV.java     # Lee y valida CSV
│   ├── PrecioEsios.java           # API ESIOS (HttpClient + regex)
│   ├── Factura.java               # Resultado: 8 campos planos
│   ├── CalculadoraFactura.java    # Cálculo único con fórmulas
│   ├── Formatos.java              # Formato salida (versión propia)
│   └── TestCalculadora.java       # Test unitario con valores esperados
├── datos/
│   └── consumo-ejemplo-enero-2026.csv   # CSV ejemplo (744 horas enero)
├── bin/                           # Compilados (generado al compilar)
└── README.md
```


---

## Requisitos

- **Java 17+** (usa `java.time`, `java.net.http`)
- **Token ESIOS** (solo para opción 2): gratis en https://www.esios.ree.es/
  ```bash
  export ESIOS_TOKEN="tu_token"
  ```

---

## Compilar

```bash
cd LuisBrailleDAM2/AccesoDatos/CalculadoraPVPCCalculadoraPVPC
javac -d bin src/*.java
```
> Los `.class` se generan en `bin/`, no en `src/`.

---

## Ejecutar

### Modo interactivo (menú) — **uso normal**

```bash
# Con CSV por defecto (datos/consumo-ejemplo-enero-2026.csv)
java -cp bin Main

# Con tu propio CSV
java -cp bin Main /ruta/a/tu/consumo.csv
```

**Menú que aparece:**
```
=== CALCULADORA PVPC ===
Fichero: datos/consumo-ejemplo-enero-2026.csv
Registros: 744

1. Calcular con precio manual (€/kWh)
2. Calcular con precio ESIOS (API Red Eléctrica)
0. Salir
Opción: 
```

> En la opción 2 (ESIOS), si pulsas **Enter sin escribir fecha**, usa la fecha de hoy automáticamente.

---

## Ejemplo rápido

```bash
$ java -cp bin Main datos/consumo-ejemplo-enero-2026.csv

Leídos 744 registros de consumo desde datos/consumo-ejemplo-enero-2026.csv

=== CALCULADORA PVPC ===
Fichero: datos/consumo-ejemplo-enero-2026.csv
Registros: 744

1. Calcular con precio manual (€/kWh)
2. Calcular con precio ESIOS (API Red Eléctrica)
0. Salir
Opción: 1
Introduzca precio energía (€/kWh): 0.10

=== FACTURA PVPC - MANUAL (0.1 €/kWh) ===
Consumo total (kWh):      349,95
Energía:                  34,99 €
Potencia:                 3,88 €
Impuesto Eléctrico:       1,99 €
Alquiler Contador:        0,82 €
Base Imponible:           41,69 €
IVA (21%):                8,75 €
TOTAL A PAGAR:            50,44 €

=== CALCULADORA PVPC ===
...
Opción: 0
Saliendo...
```

---

## Formato CSV de entrada

```csv
fecha_hora,consumo_kwh
2026-01-01T00:00:00+01:00,0.21
2026-01-01T01:00:00+01:00,0.16
...
```
- Cabecera obligatoria: `fecha_hora,consumo_kwh`
- Fechas ISO-8601 con zona (`+01:00`)
- Una línea por hora

---
## Fórmulas utilizadas

| Concepto              | Fórmula                                               |
| --------------------- | ----------------------------------------------------- |
| **Energía**           | Σ(consumo_kwh) × precio_medio_€/kWh                   |
| **Potencia**          | 3.88 €/mes (fijo 31 días, potencias 3.4896/1.4317 kW) |
| **Imp. Eléctrico**    | (Energía + Potencia) × 5.1127%                        |
| **Alquiler Contador** | 31 días × 0.0266 €/día = 0,82 €                       |
| **Base Imponible**    | Energía + Potencia + Imp. Eléctrico + Alquiler        |
| **IVA**               | Base Imponible × 21%                                  |
| **TOTAL**             | Base Imponible + IVA                                  |

*Redondeo a 2 decimales: `Math.round(x * 100.0) / 100.0`*