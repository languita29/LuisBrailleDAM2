import java.util.LinkedList;

public class Suministro implements Comparable<Suministro> {
    private int id;
    private int proveedorId;
    private int productoId;
    private String referenciaProveedor;
    private double precioCompra;
    private int plazoEntregaDias;

    public Suministro(int id, int proveedorId, int productoId, String referenciaProveedor, double precioCompra, int plazoEntregaDias) {
        this.id = id;
        this.proveedorId = proveedorId;
        this.productoId = productoId;
        this.referenciaProveedor = referenciaProveedor;
        this.precioCompra = precioCompra;
        this.plazoEntregaDias = plazoEntregaDias;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getProveedorId() {
        return proveedorId;
    }

    public void setProveedorId(int proveedorId) {
        this.proveedorId = proveedorId;
    }

    public int getProductoId() {
        return productoId;
    }

    public void setProductoId(int productoId) {
        this.productoId = productoId;
    }

    public String getReferenciaProveedor() {
        return referenciaProveedor;
    }

    public void setReferenciaProveedor(String referenciaProveedor) {
        this.referenciaProveedor = referenciaProveedor;
    }

    public double getPrecioCompra() {
        return precioCompra;
    }

    public void setPrecioCompra(double precioCompra) {
        this.precioCompra = precioCompra;
    }

    public int getPlazoEntregaDias() {
        return plazoEntregaDias;
    }

    public void setPlazoEntregaDias(int plazoEntregaDias) {
        this.plazoEntregaDias = plazoEntregaDias;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getProveedorId() + "\t" + getProductoId() + "\t" + getReferenciaProveedor() + "\t" + getPrecioCompra() + "\t" + getPlazoEntregaDias();
    }

    @Override
    public int compareTo(Suministro o) {
        int cmp = Integer.compare(this.proveedorId, o.getProveedorId());
        if (cmp == 0) {
            cmp = Integer.compare(this.productoId, o.getProductoId());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<Suministro> lista) {
        int max = 0;
        for (Suministro s : lista) {
            if (s.getId() > max) max = s.getId();
        }
        return max + 1;
    }
}