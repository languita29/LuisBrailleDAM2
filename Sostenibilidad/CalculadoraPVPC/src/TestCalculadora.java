import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.LinkedList;
import java.util.List;

/**
 * Test unitario de la calculadora PVPC.
 * Replica los valores esperados del test del compañero (TestCalculadoraFactura).
 */
public class TestCalculadora {

    public static void main(String[] args) {
        System.out.println("=== TEST CALCULADORA PVPC ===");
        System.out.println();

        // Crear datos de prueba: 744 horas de enero (31 días × 24 horas) = 148.8 kWh total
        // El test del compañero usa consumo constante 0.2 kWh/h → 744 * 0.2 = 148.8 kWh
        List<ConsumoHora> consumos = new LinkedList<>();
        LocalDate fechaBase = LocalDate.of(2026, 1, 1);

        for (int dia = 0; dia < 31; dia++) {
            for (int hora = 0; hora < 24; hora++) {
                OffsetDateTime fechaHora = fechaBase.plusDays(dia).atTime(hora, 0).atOffset(ZoneOffset.ofHours(1));
                consumos.add(new ConsumoHora(fechaHora, 0.2));
            }
        }

        System.out.println("Registros de prueba: " + consumos.size());
        double kwhTotal = 0;
        for (ConsumoHora c : consumos) {
            kwhTotal += c.getConsumoKwh();
        }
        System.out.println("kWh total: " + kwhTotal);
        System.out.println();

        // Test 1: Precio manual 0.10 €/kWh
        System.out.println("--- Test 1: Precio manual 0.10 €/kWh ---");
        Factura f1 = CalculadoraFactura.calcular(consumos, 0.10);
        System.out.println(Formatos.facturaLista(
            f1.getKwhTotal(), f1.getEnergia(), f1.getPotencia(),
            f1.getImpuestoElectrico(), f1.getAlquilerContador(),
            f1.getBaseImponible(), f1.getIva(), f1.getTotal()
        ));
        System.out.println();

        // Verificar valores esperados (del test del compañero)
        // kwhTotal = 148.8
        // energia = 148.8 * 0.10 = 14.88
        // potencia = 3.88 (hardcodeado para 31 días)
        // impuestoElectrico = (14.88 + 3.88) * 0.051127 = 18.76 * 0.051127 = 0.959... ≈ 0.96
        // alquilerContador = 0.0266 * 31 = 0.8246 ≈ 0.82
        // baseImponible = 14.88 + 3.88 + 0.96 + 0.82 = 20.54
        // iva = 20.54 * 0.21 = 4.3134 ≈ 4.31
        // total = 20.54 + 4.31 = 24.85

        verificar("kwhTotal", f1.getKwhTotal(), 148.8);
        verificar("energia", f1.getEnergia(), 14.88);
        verificar("potencia", f1.getPotencia(), 3.88);
        verificar("impuestoElectrico", f1.getImpuestoElectrico(), 0.96);
        verificar("alquilerContador", f1.getAlquilerContador(), 0.82);
        verificar("baseImponible", f1.getBaseImponible(), 20.54);
        verificar("iva", f1.getIva(), 4.31);
        verificar("total", f1.getTotal(), 24.85);

        System.out.println();

        // Test 2: Precio manual 0.15 €/kWh
        System.out.println("--- Test 2: Precio manual 0.15 €/kWh ---");
        Factura f2 = CalculadoraFactura.calcular(consumos, 0.15);
        System.out.println(Formatos.facturaLista(
            f2.getKwhTotal(), f2.getEnergia(), f2.getPotencia(),
            f2.getImpuestoElectrico(), f2.getAlquilerContador(),
            f2.getBaseImponible(), f2.getIva(), f2.getTotal()
        ));
        System.out.println();

        // energia = 148.8 * 0.15 = 22.32
        // potencia = 3.88
        // impuestoElectrico = (22.32 + 3.88) * 0.051127 = 26.20 * 0.051127 = 1.3395 ≈ 1.34
        // alquilerContador = 0.82
        // baseImponible = 22.32 + 3.88 + 1.34 + 0.82 = 28.36
        // iva = 28.36 * 0.21 = 5.9556 ≈ 5.96
        // total = 28.36 + 5.96 = 34.32

        verificar("kwhTotal", f2.getKwhTotal(), 148.8);
        verificar("energia", f2.getEnergia(), 22.32);
        verificar("potencia", f2.getPotencia(), 3.88);
        verificar("impuestoElectrico", f2.getImpuestoElectrico(), 1.34);
        verificar("alquilerContador", f2.getAlquilerContador(), 0.82);
        verificar("baseImponible", f2.getBaseImponible(), 28.36);
        verificar("iva", f2.getIva(), 5.96);
        verificar("total", f2.getTotal(), 34.32);

        System.out.println();
        System.out.println("=== TEST COMPLETADO ===");
    }

    private static void verificar(String nombre, double actual, double esperado) {
        boolean ok = Math.abs(actual - esperado) < 0.015; // Tolerancia 1.5 centésimas por redondeo
        String estado = ok ? "✓" : "✗";
        System.out.printf("%s %s: esperado=%.2f, actual=%.2f%n", estado, nombre, esperado, actual);
    }
}