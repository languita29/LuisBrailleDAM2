import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.LocalDate;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Obtiene el precio PVPC desde la API ESIOS (Red Eléctrica de España).
 * Indicador 1001, zona 8741 (Península), precios en EUR/MWh.
 * Requiere variable de entorno ESIOS_TOKEN con el token de acceso.
 */
public class PrecioEsios {

    private static final String INDICADOR = "1001";
    private static final String ZONA = "8741"; // Península
    private static final String URL_BASE = "https://api.esios.ree.es/indicators/" + INDICADOR;

    /**
     * Obtiene el precio medio del día en €/kWh (convierte de EUR/MWh).
     *
     * @param fecha Fecha para la que obtener el precio
     * @return Precio medio en €/kWh, o -1.0 si hay error
     */
    public static double obtenerPrecioMedioDia(LocalDate fecha) {
        String token = System.getenv("ESIOS_TOKEN");
        if (token == null || token.isEmpty()) {
            System.err.println("Error: Variable de entorno ESIOS_TOKEN no definida");
            System.err.println("Obten tu token gratis en https://www.esios.ree.es/");
            return -1.0;
        }

        String url = URL_BASE + "?start_date=" + fecha + "T00:00:00Z&end_date=" + fecha + "T23:59:59Z&geo_ids[]=" + ZONA;

        HttpClient client = HttpClient.newHttpClient();
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(url))
                .header("Accept", "application/json")
                .header("User-Agent", "CalculadoraPVPC/1.0")
                .header("x-api-key", token)
                .build();

        try {
            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());

            if (response.statusCode() != 200) {
                System.err.println("Error HTTP: " + response.statusCode());
                if (response.statusCode() == 401 || response.statusCode() == 403) {
                    System.err.println("Token inválido o sin permisos. Verifica tu ESIOS_TOKEN.");
                    System.err.println("Respuesta: " + response.body());
                }
                return -1.0;
            }

            String json = response.body();

            // Extraer valores del JSON usando regex (patrón "value":XXXX.XX)
            Pattern pattern = Pattern.compile("\"value\":\\s*([0-9]+\\.?[0-9]*)");
            Matcher matcher = pattern.matcher(json);

            double suma = 0.0;
            int count = 0;

            while (matcher.find()) {
                double valorMwh = Double.parseDouble(matcher.group(1)); // EUR/MWh
                suma += valorMwh;
                count++;
            }

            if (count == 0) {
                System.err.println("No se encontraron valores en la respuesta ESIOS");
                return -1.0;
            }

            double mediaMwh = suma / count;
            double mediaKwh = mediaMwh / 1000.0; // Convertir EUR/MWh a EUR/kWh

            // Redondeo a 6 decimales (estilo Gasolinera)
            return Math.round(mediaKwh * 1000000.0) / 1000000.0;

        } catch (IOException | InterruptedException e) {
            System.err.println("Error consultando ESIOS: " + e.getMessage());
            return -1.0;
        }
    }
}