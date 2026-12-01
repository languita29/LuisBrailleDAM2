import java.util.LinkedList;

public class ProductoEnvasado extends Producto {
    private int productoId;
    private String formatoEnvase;

    public ProductoEnvasado(int id, String referenciaComercial, String descripcion, double precioVenta, String estadoComercializacion, int productoId, String formatoEnvase) {
        super(id, referenciaComercial, descripcion, precioVenta, "envasado", estadoComercializacion);
        this.productoId = productoId;
        this.formatoEnvase = formatoEnvase;
    }

    public int getProductoId() {
        return productoId;
    }

    public void setProductoId(int productoId) {
        this.productoId = productoId;
    }

    public String getFormatoEnvase() {
        return formatoEnvase;
    }

    public void setFormatoEnvase(String formatoEnvase) {
        this.formatoEnvase = formatoEnvase;
    }

    @Override
    public boolean validarCantidad(double cantidad) {
        // Envasado: cantidad debe ser entero positivo
        if (cantidad <= 0) return false;
        // Verificar que es un número entero (sin decimales)
        return cantidad == Math.floor(cantidad) && !Double.isInfinite(cantidad);
    }

    @Override
    public double calcularImporte(double cantidad) {
        if (!validarCantidad(cantidad)) {
            throw new IllegalArgumentException("Cantidad inválida para producto envasado: " + cantidad + " (debe ser entero positivo)");
        }
        // Redondeo a 2 decimales
        double importe = cantidad * getPrecioVenta();
        return Math.round(importe * 100.0) / 100.0;
    }

    @Override
    public String toString() {
        return super.toString() + "\t" + getFormatoEnvase();
    }

    }