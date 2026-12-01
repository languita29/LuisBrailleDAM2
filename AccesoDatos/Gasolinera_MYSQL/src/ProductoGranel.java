import java.util.LinkedList;

public class ProductoGranel extends Producto {
    private int productoId;
    private int precisionPesada; // número de decimales permitidos (ej: 3 = 0.001 kg)

    public ProductoGranel(int id, String referenciaComercial, String descripcion, double precioVenta, String estadoComercializacion, int productoId, int precisionPesada) {
        super(id, referenciaComercial, descripcion, precioVenta, "granel", estadoComercializacion);
        this.productoId = productoId;
        this.precisionPesada = precisionPesada;
    }

    public int getProductoId() {
        return productoId;
    }

    public void setProductoId(int productoId) {
        this.productoId = productoId;
    }

    public int getPrecisionPesada() {
        return precisionPesada;
    }

    public void setPrecisionPesada(int precisionPesada) {
        this.precisionPesada = precisionPesada;
    }

    @Override
    public boolean validarCantidad(double cantidad) {
        // Granel: cantidad debe ser positiva y respetar la precisión de pesada
        if (cantidad <= 0) return false;

        // Verificar que la cantidad no tenga más decimales de los permitidos
        // Ej: precisionPesada=3 -> máx 3 decimales (0.001)
        //     precisionPesada=2 -> máx 2 decimales (0.01)
        double factor = Math.pow(10, precisionPesada);
        double redondeado = Math.round(cantidad * factor) / factor;
        return Math.abs(cantidad - redondeado) < 1e-10;
    }

    @Override
    public double calcularImporte(double cantidad) {
        if (!validarCantidad(cantidad)) {
            throw new IllegalArgumentException("Cantidad inválida para producto a granel: " + cantidad + " (máx " + precisionPesada + " decimales)");
        }
        double importe = cantidad * getPrecioVenta();
        return Math.round(importe * 100.0) / 100.0;
    }

    @Override
    public String toString() {
        return super.toString() + "\t" + getPrecisionPesada();
    }

    }