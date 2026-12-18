import java.util.Locale;

/**
 * Utilidades de formato para salida en consola (es-ES).
 * Versión propia, inspirada en la del compañero pero con API distinta.
 */
public final class Formatos {

    private static final Locale ES = Locale.forLanguageTag("es-ES");

    private Formatos() {
    }

    // --- Formato de números ---

    public static String euros(double valor) {
        return String.format(ES, "%.2f", valor);
    }

    public static String eurosConSimbolo(double valor) {
        return String.format(ES, "%.2f €", valor);
    }

    public static String precioKwh(double valor) {
        return String.format(ES, "%.6f", valor);
    }

    public static String porcentaje(double valor) {
        return String.format(ES, "%.2f%%", valor * 100);
    }

    public static String kwh(double valor) {
        return String.format(ES, "%.2f", valor);
    }

    public static String numero(double valor, int decimales) {
        return String.format(ES, "%." + decimales + "f", valor);
    }

    // --- Factura en lista (clave: valor) ---

    public static String facturaLista(double kwh, double energia, double potencia,
            double impElectrico, double alqContador,
            double baseImp, double iva, double total) {
        StringBuilder sb = new StringBuilder();
        sb.append("Consumo total (kWh):      ").append(kwh(kwh)).append('\n');
        sb.append("Energía:                  ").append(eurosConSimbolo(energia)).append('\n');
        sb.append("Potencia:                 ").append(eurosConSimbolo(potencia)).append('\n');
        sb.append("Impuesto Eléctrico:       ").append(eurosConSimbolo(impElectrico)).append('\n');
        sb.append("Alquiler Contador:        ").append(eurosConSimbolo(alqContador)).append('\n');
        sb.append("Base Imponible:           ").append(eurosConSimbolo(baseImp)).append('\n');
        sb.append("IVA (21%):                ").append(eurosConSimbolo(iva)).append('\n');
        sb.append("TOTAL A PAGAR:            ").append(eurosConSimbolo(total));
        return sb.toString();
    }

    // --- Cabeceras genéricas ---

    public static String separador(int ancho) {
        return "-".repeat(Math.max(1, ancho));
    }

    public static String centrado(String texto, int ancho) {
        if (texto.length() >= ancho) return texto;
        int izq = (ancho - texto.length()) / 2;
        return " ".repeat(izq) + texto;
    }
}