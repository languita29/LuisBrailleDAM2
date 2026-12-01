import java.time.LocalDate;
import java.util.LinkedList;

public class InscripcionCampaña implements Comparable<InscripcionCampaña> {
    private int id;
    private int clienteId;
    private int campañaId;
    private LocalDate fechaInscripcion;

    public InscripcionCampaña(int id, int clienteId, int campañaId, LocalDate fechaInscripcion) {
        this.id = id;
        this.clienteId = clienteId;
        this.campañaId = campañaId;
        this.fechaInscripcion = fechaInscripcion;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getClienteId() {
        return clienteId;
    }

    public void setClienteId(int clienteId) {
        this.clienteId = clienteId;
    }

    public int getCampañaId() {
        return campañaId;
    }

    public void setCampañaId(int campañaId) {
        this.campañaId = campañaId;
    }

    public LocalDate getFechaInscripcion() {
        return fechaInscripcion;
    }

    public void setFechaInscripcion(LocalDate fechaInscripcion) {
        this.fechaInscripcion = fechaInscripcion;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getClienteId() + "\t" + getCampañaId() + "\t" + getFechaInscripcion();
    }

    @Override
    public int compareTo(InscripcionCampaña o) {
        int cmp = Integer.compare(this.clienteId, o.getClienteId());
        if (cmp == 0) {
            cmp = Integer.compare(this.campañaId, o.getCampañaId());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<InscripcionCampaña> lista) {
        int max = 0;
        for (InscripcionCampaña i : lista) {
            if (i.getId() > max) max = i.getId();
        }
        return max + 1;
    }
}