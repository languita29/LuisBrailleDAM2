import java.time.LocalDate;
import java.util.LinkedList;

/**
 * Demostración de validación de cantidades y cálculo de importes
 * según la modalidad del producto (envasado / granel).
 *
 * Requisito Fase 1 §157: "Implementad en Java la validación de cantidades
 * y el cálculo de importes según la modalidad del producto. Preparad una
 * demostración breve que trate conjuntamente productos de las dos modalidades
 * y muestre sus comportamientos. No necesita guardar ni leer datos de MySQL."
 */
public class DemoValidacionProductos {

    public static void main(String[] args) {
        System.out.println("================================================================");
        System.out.println("DEMO: Validación cantidades y cálculo importes por modalidad");
        System.out.println("================================================================");
        System.out.println();

        // --- Crear productos de ejemplo (simulando datos de BD) ---

        // Producto envasado: Café molido 250g, 4.50 €/ud, formato "Bolsa 250g"
        ProductoEnvasado cafe = new ProductoEnvasado(
            1, "ENV-001", "Café molido 250g", 4.50, "activo", 1, "Bolsa 250g"
        );

        // Producto envasado: Agua 1.5L, 0.90 €/ud
        ProductoEnvasado agua = new ProductoEnvasado(
            2, "ENV-003", "Agua mineral 1.5L", 0.90, "activo", 3, "Botella 1.5L"
        );

        // Producto granel: Almendras, 12.00 €/kg, precisión 3 decimales (0.001 kg = 1g)
        ProductoGranel almendras = new ProductoGranel(
            3, "GRN-001", "Almendras crudas", 12.00, "activo", 6, 3
        );

        // Producto granel: Pipas, 3.80 €/kg, precisión 2 decimales (0.01 kg = 10g)
        ProductoGranel pipas = new ProductoGranel(
            4, "GRN-003", "Pipas girasol", 3.80, "activo", 8, 2
        );

        // Producto retirado (trazabilidad) - envasado
        ProductoEnvasado legumbres = new ProductoEnvasado(
            5, "ENV-005", "Legumbres bote 400g", 1.60, "retirado", 5, "Bote 400g"
        );

        // --- Pruebas con productos ENVASADOS (unidades enteras) ---
        System.out.println(">>> PRODUCTOS ENVASADOS (cantidad = unidades enteras)");
        System.out.println("-----------------------------------------------------------");

        probarProductoEnvasado(cafe, 2);   // Válido: 2 unidades
        probarProductoEnvasado(cafe, 1);   // Válido: 1 unidad
        probarProductoEnvasado(cafe, 0);   // Inválido: 0
        probarProductoEnvasado(cafe, -1);  // Inválido: negativo
        probarProductoEnvasado(cafe, 1.5); // Inválido: decimal
        probarProductoEnvasado(cafe, 2.0); // Válido: 2.0 == entero

        System.out.println();

        probarProductoEnvasado(agua, 3);   // Válido: 3 unidades
        probarProductoEnvasado(agua, 2.5); // Inválido: decimal

        System.out.println();

        // Producto retirado (solo trazabilidad, no se vende)
        System.out.println("Producto RETIRADO (solo trazabilidad): " + legumbres.getReferenciaComercial());
        System.out.println("  Estado: " + legumbres.getEstadoComercializacion());
        System.out.println("  validarCantidad(1) = " + legumbres.validarCantidad(1) + " (pero no debería venderse)");
        System.out.println();

        // --- Pruebas con productos A GRANEL (cantidad decimal con precisión) ---
        System.out.println(">>> PRODUCTOS A GRANEL (cantidad = kg con precisión)");
        System.out.println("-----------------------------------------------------------");

        // Almendras: precisión 3 decimales (0.001 kg = 1g)
        probarProductoGranel(almendras, 0.500);  // Válido: 500g (3 decimales)
        probarProductoGranel(almendras, 0.250);  // Válido: 250g
        probarProductoGranel(almendras, 1.000);  // Válido: 1kg
        probarProductoGranel(almendras, 0.123);  // Válido: 123g
        probarProductoGranel(almendras, 0.1234); // Inválido: 4 decimales
        probarProductoGranel(almendras, -0.100); // Inválido: negativo
        probarProductoGranel(almendras, 0);      // Inválido: cero

        System.out.println();

        // Pipas: precisión 2 decimales (0.01 kg = 10g)
        probarProductoGranel(pipas, 0.30);   // Válido: 300g (2 decimales)
        probarProductoGranel(pipas, 0.25);   // Válido: 250g
        probarProductoGranel(pipas, 0.333);  // Inválido: 3 decimales
        probarProductoGranel(pipas, 0.01);   // Válido: 10g (mínimo precisión)

        System.out.println();

        // --- Demostración polimórfica: tratar ambos tipos conjuntamente ---
        System.out.println(">>> POLIMORFISMO: Tratando ambas modalidades juntas");
        System.out.println("-----------------------------------------------------------");

        LinkedList<Producto> carrito = new LinkedList<>();
        carrito.add(cafe);
        carrito.add(agua);
        carrito.add(almendras);
        carrito.add(pipas);

        // Cantidades para cada producto en el carrito
        double[] cantidades = {2, 3, 0.500, 0.30}; // 2 cafés, 3 aguas, 0.5kg almendras, 0.3kg pipas

        System.out.println("TICKET DE COMPRA:");
        System.out.println("-----------------");
        double total = 0.0;

        for (int i = 0; i < carrito.size(); i++) {
            Producto p = carrito.get(i);
            double cant = cantidades[i];

            if (p.validarCantidad(cant)) {
                double importe = p.calcularImporte(cant);
                total += importe;
                System.out.printf("  %s x %.3f = %.2f €%n",
                    p.getDescripcion(), cant, importe);
            } else {
                System.out.printf("  %s x %.3f = CANTIDAD INVÁLIDA%n",
                    p.getDescripcion(), cant);
            }
        }

        System.out.println("-----------------");
        System.out.printf("TOTAL: %.2f €%n", total);
        System.out.println();

        // --- Casos límite y errores ---
        System.out.println(">>> CASOS LÍMITE Y ERRORES");
        System.out.println("-----------------------------------------------------------");

        // Intentar calcular importe con cantidad inválida (lanza excepción)
        System.out.println("Excepción al calcular importe con cantidad inválida:");
        try {
            cafe.calcularImporte(1.5);
        } catch (IllegalArgumentException e) {
            System.out.println("  " + e.getMessage());
        }

        try {
            almendras.calcularImporte(0.1234);
        } catch (IllegalArgumentException e) {
            System.out.println("  " + e.getMessage());
        }

        System.out.println();

        // --- Resumen de reglas ---
        System.out.println(">>> RESUMEN DE REGLAS DE VALIDACIÓN");
        System.out.println("-----------------------------------------------------------");
        System.out.println("ENVASADO:");
        System.out.println("  - Cantidad > 0");
        System.out.println("  - Cantidad debe ser entero (sin parte decimal)");
        System.out.println("  - Ej: 1, 2, 3 ✓  |  1.5, 0, -1 ✗");
        System.out.println();
        System.out.println("GRANEL:");
        System.out.println("  - Cantidad > 0");
        System.out.println("  - Cantidad respeta precisión de pesada del producto");
        System.out.println("  - precisionPesada=3 -> máx 3 decimales (0.001 kg = 1g)");
        System.out.println("  - precisionPesada=2 -> máx 2 decimales (0.01 kg = 10g)");
        System.out.println("  - Ej (prec=3): 0.500, 0.123 ✓  |  0.1234, 0, -0.1 ✗");
        System.out.println();
        System.out.println("AMBOS:");
        System.out.println("  - Importe = cantidad * precioUnitario (redondeado a 2 decimales)");
        System.out.println("  - Precio guardado en línea_venta (snapshot), no recalcula con catálogo");
        System.out.println("  - Productos 'retirado' solo para trazabilidad, no venta normal");
        System.out.println();
        System.out.println("================================================================");
        System.out.println("FIN DEMO");
        System.out.println("================================================================");
    }

    private static void probarProductoEnvasado(ProductoEnvasado p, double cantidad) {
        boolean valido = p.validarCantidad(cantidad);
        String estado = valido ? "✓ VÁLIDO" : "✗ INVÁLIDO";
        String importe = "";
        if (valido) {
            importe = " -> " + p.calcularImporte(cantidad) + " €";
        }
        System.out.printf("  %-25s | Cantidad: %6.2f | %s%s%n",
            p.getDescripcion(), cantidad, estado, importe);
    }

    private static void probarProductoGranel(ProductoGranel p, double cantidad) {
        boolean valido = p.validarCantidad(cantidad);
        String estado = valido ? "✓ VÁLIDO" : "✗ INVÁLIDO";
        String importe = "";
        if (valido) {
            importe = " -> " + p.calcularImporte(cantidad) + " €";
        }
        System.out.printf("  %-25s | Cantidad: %6.3f kg (prec=%d) | %s%s%n",
            p.getDescripcion(), cantidad, p.getPrecisionPesada(), estado, importe);
    }
}