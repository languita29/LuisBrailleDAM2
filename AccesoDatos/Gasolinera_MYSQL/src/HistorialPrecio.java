import java.time.LocalDateTime;
import java.util.LinkedList;

public class HistorialPrecio implements Comparable<HistorialPrecio> {
    private int id;
    private int productoId;
    private double precioAnterior;
    private double precioNuevo;
    private LocalDateTime fechaHoraCambio;

    public HistorialPrecio(int id, int productoId, double precioAnterior, double precioNuevo, LocalDateTime fechaHoraCambio) {
        this.id = id;
        this.productoId = productoId;
        this.precioAnterior = precioAnterior;
        this.precioNuevo = precioNuevo;
        this.fechaHoraCambio = fechaHoraCambio;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getProductoId() {
        return productoId;
    }

    public void setProductoId(int productoId) {
        this.productoId = productoId;
    }

    public double getPrecioAnterior() {
        return precioAnterior;
    }

    public void setPrecioAnterior(double precioAnterior) {
        this.precioAnterior = precioAnterior;
    }

    public double getPrecioNuevo() {
        return precioNuevo;
    }

    public void setPrecioNuevo(double precioNuevo) {
        this.precioNuevo = precioNuevo;
    }

    public LocalDateTime getFechaHoraCambio() {
        return fechaHoraCambio;
    }

    public void setFechaHoraCambio(LocalDateTime fechaHoraCambio) {
        this.fechaHoraCambio = fechaHoraCambio;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getProductoId() + "\t" + getPrecioAnterior() + "\t" + getPrecioNuevo() + "\t" + getFechaHoraCambio();
    }

    @Override
    public int compareTo(HistorialPrecio o) {
        // Orden por fecha descendente + id
        int cmp = o.getFechaHoraCambio().compareTo(this.fechaHoraCambio);
        if (cmp == 0) {
            cmp = Integer.compare(this.id, o.getId());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<HistorialPrecio> lista) {
        int max = 0;
        for (HistorialPrecio h : lista) {
            if (h.getId() > max) max = h.getId();
        }
        return max + 1;
    }
}