import java.time.LocalDate;
import java.util.LinkedList;

public class TarjetaFidelizacion implements Comparable<TarjetaFidelizacion> {
    private int id;
    private String numeroTarjeta;
    private LocalDate fechaEmision;
    private Integer clienteId; // nullable (sin asignar)
    private LocalDate fechaAsignacion; // nullable

    public TarjetaFidelizacion(int id, String numeroTarjeta, LocalDate fechaEmision, Integer clienteId, LocalDate fechaAsignacion) {
        this.id = id;
        this.numeroTarjeta = numeroTarjeta;
        this.fechaEmision = fechaEmision;
        this.clienteId = clienteId;
        this.fechaAsignacion = fechaAsignacion;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNumeroTarjeta() {
        return numeroTarjeta;
    }

    public void setNumeroTarjeta(String numeroTarjeta) {
        this.numeroTarjeta = numeroTarjeta;
    }

    public LocalDate getFechaEmision() {
        return fechaEmision;
    }

    public void setFechaEmision(LocalDate fechaEmision) {
        this.fechaEmision = fechaEmision;
    }

    public Integer getClienteId() {
        return clienteId;
    }

    public void setClienteId(Integer clienteId) {
        this.clienteId = clienteId;
    }

    public LocalDate getFechaAsignacion() {
        return fechaAsignacion;
    }

    public void setFechaAsignacion(LocalDate fechaAsignacion) {
        this.fechaAsignacion = fechaAsignacion;
    }

    public boolean estaAsignada() {
        return clienteId != null;
    }

    @Override
    public String toString() {
        String cli = clienteId != null ? clienteId.toString() : "SIN ASIGNAR";
        String fas = fechaAsignacion != null ? fechaAsignacion.toString() : "";
        return getId() + "\t" + getNumeroTarjeta() + "\t" + getFechaEmision() + "\t" + cli + "\t" + fas;
    }

    @Override
    public int compareTo(TarjetaFidelizacion o) {
        return this.numeroTarjeta.compareToIgnoreCase(o.getNumeroTarjeta());
    }

    public static int ultimoId(LinkedList<TarjetaFidelizacion> lista) {
        int max = 0;
        for (TarjetaFidelizacion t : lista) {
            if (t.getId() > max) max = t.getId();
        }
        return max + 1;
    }
}