import java.time.LocalDateTime;
import java.util.LinkedList;

public class Incidencia implements Comparable<Incidencia> {
    private int id;
    private String referenciaUnica;
    private int estacionId;
    private String descripcion;
    private LocalDateTime fechaHoraApertura;
    private String estado; // "abierta", "en_proceso", "cerrada"
    private Integer empleadoResponsableId; // nullable

    public Incidencia(int id, String referenciaUnica, int estacionId, String descripcion, LocalDateTime fechaHoraApertura, String estado, Integer empleadoResponsableId) {
        this.id = id;
        this.referenciaUnica = referenciaUnica;
        this.estacionId = estacionId;
        this.descripcion = descripcion;
        this.fechaHoraApertura = fechaHoraApertura;
        this.estado = estado;
        this.empleadoResponsableId = empleadoResponsableId;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getReferenciaUnica() {
        return referenciaUnica;
    }

    public void setReferenciaUnica(String referenciaUnica) {
        this.referenciaUnica = referenciaUnica;
    }

    public int getEstacionId() {
        return estacionId;
    }

    public void setEstacionId(int estacionId) {
        this.estacionId = estacionId;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public LocalDateTime getFechaHoraApertura() {
        return fechaHoraApertura;
    }

    public void setFechaHoraApertura(LocalDateTime fechaHoraApertura) {
        this.fechaHoraApertura = fechaHoraApertura;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }

    public Integer getEmpleadoResponsableId() {
        return empleadoResponsableId;
    }

    public void setEmpleadoResponsableId(Integer empleadoResponsableId) {
        this.empleadoResponsableId = empleadoResponsableId;
    }

    public boolean tieneResponsable() {
        return empleadoResponsableId != null;
    }

    @Override
    public String toString() {
        String emp = empleadoResponsableId != null ? empleadoResponsableId.toString() : "SIN ASIGNAR";
        return getId() + "\t" + getReferenciaUnica() + "\t" + getEstacionId() + "\t" + getDescripcion() + "\t" + getFechaHoraApertura() + "\t" + getEstado() + "\t" + emp;
    }

    @Override
    public int compareTo(Incidencia o) {
        // Orden por fecha apertura descendente + id
        int cmp = o.getFechaHoraApertura().compareTo(this.fechaHoraApertura);
        if (cmp == 0) {
            cmp = Integer.compare(this.id, o.getId());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<Incidencia> lista) {
        int max = 0;
        for (Incidencia i : lista) {
            if (i.getId() > max) max = i.getId();
        }
        return max + 1;
    }
}