import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.List;

/**
 * Menú interactivo principal.
 * Opciones: 1=Precio manual, 2=ESIOS API, 0=Salir
 */
public class Menu {

    private static final BufferedReader READER = new BufferedReader(new InputStreamReader(System.in));
    private static final DateTimeFormatter FORMATO_FECHA = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    /**
     * Ejecuta el menú interactivo.
     *
     * @param consumos Lista de consumos horarios ya leída
     * @param rutaCSV Ruta del CSV (para mostrar en salida)
     */
    public static void ejecutar(List<ConsumoHora> consumos, String rutaCSV) {
        boolean salir = false;

        while (!salir) {
            System.out.println();
            System.out.println("=== CALCULADORA PVPC ===");
            System.out.println("Fichero: " + rutaCSV);
            System.out.println("Registros: " + consumos.size());
            System.out.println();
            System.out.println("1. Calcular con precio manual (€/kWh)");
            System.out.println("2. Calcular con precio ESIOS (API Red Eléctrica)");
            System.out.println("0. Salir");
            System.out.print("Opción: ");

            try {
                String opcion = READER.readLine();
                if (opcion == null) {
                    break; // EOF (Ctrl+D)
                }
                opcion = opcion.trim();

                switch (opcion) {
                    case "1":
                        calcularPrecioManual(consumos, rutaCSV);
                        break;
                    case "2":
                        calcularPrecioEsios(consumos, rutaCSV);
                        break;
                    case "0":
                        System.out.println("Saliendo...");
                        salir = true;
                        break;
                    default:
                        System.out.println("Opción no válida. Intente de nuevo.");
                }
            } catch (IOException e) {
                System.err.println("Error de entrada/salida: " + e.getMessage());
                salir = true;
            }
        }
    }

    private static void calcularPrecioManual(List<ConsumoHora> consumos, String rutaCSV) {
        System.out.print("Introduzca precio energía (€/kWh): ");
        try {
            String entrada = READER.readLine();
            if (entrada == null) return;
            entrada = entrada.trim().replace(',', '.');

            double precioKwh = Double.parseDouble(entrada);
            if (precioKwh < 0) {
                System.out.println("El precio no puede ser negativo.");
                return;
            }

            Factura factura = CalculadoraFactura.calcular(consumos, precioKwh);
            mostrarFactura(factura, "MANUAL (" + precioKwh + " €/kWh)");

        } catch (NumberFormatException e) {
            System.out.println("Precio inválido. Use formato numérico (ej: 0.123456).");
        } catch (IOException e) {
            System.err.println("Error de entrada: " + e.getMessage());
        }
    }

    private static void calcularPrecioEsios(List<ConsumoHora> consumos, String rutaCSV) {
        System.out.print("Introduzca fecha (yyyy-MM-dd) para consultar ESIOS [hoy]: ");
        try {
            String entrada = READER.readLine();
            if (entrada == null) return;
            entrada = entrada.trim();

            LocalDate fecha;
            if (entrada.isEmpty()) {
                fecha = LocalDate.now();
                System.out.println("Usando fecha de hoy: " + fecha);
            } else {
                try {
                    fecha = LocalDate.parse(entrada, FORMATO_FECHA);
                } catch (DateTimeParseException e) {
                    System.out.println("Fecha inválida. Use formato yyyy-MM-dd (ej: 2026-01-15).");
                    return;
                }
            }

            System.out.println("Consultando API ESIOS para " + fecha + "...");
            double precioKwh = PrecioEsios.obtenerPrecioMedioDia(fecha);

            if (precioKwh < 0) {
                System.out.println("Error obteniendo precio de ESIOS. Intente con precio manual.");
                return;
            }

            System.out.println("Precio medio ESIOS: " + Formatos.precioKwh(precioKwh) + " €/kWh");

            Factura factura = CalculadoraFactura.calcular(consumos, precioKwh);
            mostrarFactura(factura, "ESIOS (" + fecha + ")");

        } catch (IOException e) {
            System.err.println("Error de entrada: " + e.getMessage());
        }
    }

    private static void mostrarFactura(Factura factura, String modo) {
        System.out.println();
        System.out.println("=== FACTURA PVPC - " + modo + " ===");
        System.out.println(Formatos.facturaLista(
            factura.getKwhTotal(),
            factura.getEnergia(),
            factura.getPotencia(),
            factura.getImpuestoElectrico(),
            factura.getAlquilerContador(),
            factura.getBaseImponible(),
            factura.getIva(),
            factura.getTotal()
        ));
        System.out.println();
    }
}