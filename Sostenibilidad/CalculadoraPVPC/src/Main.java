import java.io.File;
import java.util.List;

/**
 * Punto de entrada principal.
 * Uso: java Main [ruta_csv]
 * Si no se proporciona ruta, usa datos/consumo-ejemplo-enero-2026.csv
 */
public class Main {

    public static void main(String[] args) {
        String rutaCSV;

        if (args.length > 0) {
            rutaCSV = args[0];
        } else {
            rutaCSV = "datos/consumo-ejemplo-enero-2026.csv";
        }

        File fichero = new File(rutaCSV);
        if (!fichero.exists()) {
            System.err.println("Error: No se encuentra el fichero: " + rutaCSV);
            System.err.println("Uso: java Main [ruta_csv]");
            System.exit(1);
        }

        try {
            List<ConsumoHora> consumos = LecturaConsumoCSV.leer(rutaCSV);
            System.out.println("Leídos " + consumos.size() + " registros de consumo desde " + rutaCSV);
            Menu.ejecutar(consumos, rutaCSV);
        } catch (Exception e) {
            System.err.println("Error: " + e.getMessage());
            System.exit(1);
        }
    }
}