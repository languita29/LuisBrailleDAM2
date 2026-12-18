import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedList;
import java.util.List;

/**
 * Lee el CSV de consumos horarios.
 * Formato: fecha_hora,consumo_kwh (ISO-8601 con timezone, ej: 2026-01-15T03:00:00+01:00,0.345)
 */
public class LecturaConsumoCSV {

    private static final DateTimeFormatter FORMATO_FECHA = DateTimeFormatter.ISO_OFFSET_DATE_TIME;

    /**
     * Lee el fichero CSV y devuelve lista de ConsumoHora.
     * Valida: cabecera correcta, fecha parseable, consumo >= 0, sin duplicados de hora.
     *
     * @param rutaFichero Ruta al archivo CSV
     * @return Lista de ConsumoHora (LinkedList)
     * @throws IOException Si hay error de E/S
     * @throws IllegalArgumentException Si el formato del CSV no es válido
     */
    public static List<ConsumoHora> leer(String rutaFichero) throws IOException {
        List<ConsumoHora> consumos = new LinkedList<>();

        try (BufferedReader br = new BufferedReader(new FileReader(rutaFichero))) {
            String linea;
            int numLinea = 0;
            boolean primeraLinea = true;

            while ((linea = br.readLine()) != null) {
                numLinea++;
                linea = linea.trim();

                if (linea.isEmpty()) {
                    continue; // Saltar líneas vacías
                }

                if (primeraLinea) {
                    // Validar cabecera
                    if (!linea.equalsIgnoreCase("fecha_hora,consumo_kwh")) {
                        throw new IllegalArgumentException("Cabecera inválida en línea 1: se espera 'fecha_hora,consumo_kwh' pero se encontró '" + linea + "'");
                    }
                    primeraLinea = false;
                    continue;
                }

                String[] partes = linea.split(",", -1);
                if (partes.length != 2) {
                    throw new IllegalArgumentException("Línea " + numLinea + ": formato inválido, se esperan 2 campos separados por coma");
                }

                String fechaStr = partes[0].trim();
                String consumoStr = partes[1].trim();

                // Parsear fecha
                OffsetDateTime fechaHora;
                try {
                    fechaHora = OffsetDateTime.parse(fechaStr, FORMATO_FECHA);
                } catch (Exception e) {
                    throw new IllegalArgumentException("Línea " + numLinea + ": fecha inválida '" + fechaStr + "' (formato ISO-8601 con timezone requerido)");
                }

                // Parsear consumo
                double consumoKwh;
                try {
                    consumoKwh = Double.parseDouble(consumoStr);
                } catch (NumberFormatException e) {
                    throw new IllegalArgumentException("Línea " + numLinea + ": consumo inválido '" + consumoStr + "'");
                }

                if (consumoKwh < 0) {
                    throw new IllegalArgumentException("Línea " + numLinea + ": consumo negativo no permitido: " + consumoKwh);
                }

                // Verificar duplicados (misma hora)
                for (ConsumoHora existente : consumos) {
                    if (existente.getFechaHora().equals(fechaHora)) {
                        throw new IllegalArgumentException("Línea " + numLinea + ": hora duplicada " + fechaHora);
                    }
                }

                consumos.add(new ConsumoHora(fechaHora, consumoKwh));
            }

            if (consumos.isEmpty()) {
                throw new IllegalArgumentException("El fichero no contiene datos de consumo (solo cabecera)");
            }
        }

        return consumos;
    }
}