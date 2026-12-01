import java.util.LinkedList;

public class LineaVenta implements Comparable<LineaVenta> {
    private int id;
    private int ventaId;
    private int numeroOrden;
    private int productoId;
    private double cantidad;
    private double precioUnitario; // snapshot del precio en el momento
    private double importe; // cantidad * precioUnitario (guardado, no calculado)

    public LineaVenta(int id, int ventaId, int numeroOrden, int productoId, double cantidad, double precioUnitario, double importe) {
        this.id = id;
        this.ventaId = ventaId;
        this.numeroOrden = numeroOrden;
        this.productoId = productoId;
        this.cantidad = cantidad;
        this.precioUnitario = precioUnitario;
        this.importe = importe;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getVentaId() {
        return ventaId;
    }

    public void setVentaId(int ventaId) {
        this.ventaId = ventaId;
    }

    public int getNumeroOrden() {
        return numeroOrden;
    }

    public void setNumeroOrden(int numeroOrden) {
        this.numeroOrden = numeroOrden;
    }

    public int getProductoId() {
        return productoId;
    }

    public void setProductoId(int productoId) {
        this.productoId = productoId;
    }

    public double getCantidad() {
        return cantidad;
    }

    public void setCantidad(double cantidad) {
        this.cantidad = cantidad;
    }

    public double getPrecioUnitario() {
        return precioUnitario;
    }

    public void setPrecioUnitario(double precioUnitario) {
        this.precioUnitario = precioUnitario;
    }

    public double getImporte() {
        return importe;
    }

    public void setImporte(double importe) {
        this.importe = importe;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getVentaId() + "\t" + getNumeroOrden() + "\t" + getProductoId() + "\t" + getCantidad() + "\t" + getPrecioUnitario() + "\t" + getImporte();
    }

    @Override
    public int compareTo(LineaVenta o) {
        int cmp = Integer.compare(this.ventaId, o.getVentaId());
        if (cmp == 0) {
            cmp = Integer.compare(this.numeroOrden, o.getNumeroOrden());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<LineaVenta> lista) {
        int max = 0;
        for (LineaVenta l : lista) {
            if (l.getId() > max) max = l.getId();
        }
        return max + 1;
    }
}