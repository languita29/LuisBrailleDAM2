import java.time.LocalDateTime;
import java.util.LinkedList;

public class Devolucion implements Comparable<Devolucion> {
    private int id;
    private int lineaVentaId;
    private double cantidad;
    private String motivo;
    private LocalDateTime fechaHora;
    private int empleadoId;
    private double importeReintegrado;
    private boolean aptaReventa;

    public Devolucion(int id, int lineaVentaId, double cantidad, String motivo, LocalDateTime fechaHora, int empleadoId, double importeReintegrado, boolean aptaReventa) {
        this.id = id;
        this.lineaVentaId = lineaVentaId;
        this.cantidad = cantidad;
        this.motivo = motivo;
        this.fechaHora = fechaHora;
        this.empleadoId = empleadoId;
        this.importeReintegrado = importeReintegrado;
        this.aptaReventa = aptaReventa;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getLineaVentaId() {
        return lineaVentaId;
    }

    public void setLineaVentaId(int lineaVentaId) {
        this.lineaVentaId = lineaVentaId;
    }

    public double getCantidad() {
        return cantidad;
    }

    public void setCantidad(double cantidad) {
        this.cantidad = cantidad;
    }

    public String getMotivo() {
        return motivo;
    }

    public void setMotivo(String motivo) {
        this.motivo = motivo;
    }

    public LocalDateTime getFechaHora() {
        return fechaHora;
    }

    public void setFechaHora(LocalDateTime fechaHora) {
        this.fechaHora = fechaHora;
    }

    public int getEmpleadoId() {
        return empleadoId;
    }

    public void setEmpleadoId(int empleadoId) {
        this.empleadoId = empleadoId;
    }

    public double getImporteReintegrado() {
        return importeReintegrado;
    }

    public void setImporteReintegrado(double importeReintegrado) {
        this.importeReintegrado = importeReintegrado;
    }

    public boolean isAptaReventa() {
        return aptaReventa;
    }

    public void setAptaReventa(boolean aptaReventa) {
        this.aptaReventa = aptaReventa;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getLineaVentaId() + "\t" + getCantidad() + "\t" + getMotivo() + "\t" + getFechaHora() + "\t" + getEmpleadoId() + "\t" + getImporteReintegrado() + "\t" + (aptaReventa ? "SI" : "NO");
    }

    @Override
    public int compareTo(Devolucion o) {
        // Orden por fecha descendente + id
        int cmp = o.getFechaHora().compareTo(this.fechaHora);
        if (cmp == 0) {
            cmp = Integer.compare(this.id, o.getId());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<Devolucion> lista) {
        int max = 0;
        for (Devolucion d : lista) {
            if (d.getId() > max) max = d.getId();
        }
        return max + 1;
    }
}