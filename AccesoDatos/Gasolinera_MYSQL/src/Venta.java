import java.time.LocalDateTime;
import java.util.LinkedList;

public class Venta implements Comparable<Venta> {
    private int id;
    private String referenciaTicket;
    private int estacionId;
    private int empleadoId;
    private Integer clienteId; // nullable (compra anónima)
    private LocalDateTime fechaHora;
    private String estadoCobro; // "pendiente", "parcial", "pagado"

    public Venta(int id, String referenciaTicket, int estacionId, int empleadoId, Integer clienteId, LocalDateTime fechaHora, String estadoCobro) {
        this.id = id;
        this.referenciaTicket = referenciaTicket;
        this.estacionId = estacionId;
        this.empleadoId = empleadoId;
        this.clienteId = clienteId;
        this.fechaHora = fechaHora;
        this.estadoCobro = estadoCobro;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getReferenciaTicket() {
        return referenciaTicket;
    }

    public void setReferenciaTicket(String referenciaTicket) {
        this.referenciaTicket = referenciaTicket;
    }

    public int getEstacionId() {
        return estacionId;
    }

    public void setEstacionId(int estacionId) {
        this.estacionId = estacionId;
    }

    public int getEmpleadoId() {
        return empleadoId;
    }

    public void setEmpleadoId(int empleadoId) {
        this.empleadoId = empleadoId;
    }

    public Integer getClienteId() {
        return clienteId;
    }

    public void setClienteId(Integer clienteId) {
        this.clienteId = clienteId;
    }

    public boolean esAnonima() {
        return clienteId == null;
    }

    public LocalDateTime getFechaHora() {
        return fechaHora;
    }

    public void setFechaHora(LocalDateTime fechaHora) {
        this.fechaHora = fechaHora;
    }

    public String getEstadoCobro() {
        return estadoCobro;
    }

    public void setEstadoCobro(String estadoCobro) {
        this.estadoCobro = estadoCobro;
    }

    public boolean estaPagada() {
        return "pagado".equalsIgnoreCase(estadoCobro);
    }

    public boolean estaPendiente() {
        return "pendiente".equalsIgnoreCase(estadoCobro);
    }

    public boolean esParcial() {
        return "parcial".equalsIgnoreCase(estadoCobro);
    }

    @Override
    public String toString() {
        String cli = clienteId != null ? clienteId.toString() : "ANÓNIMA";
        return getId() + "\t" + getReferenciaTicket() + "\t" + getEstacionId() + "\t" + getEmpleadoId() + "\t" + cli + "\t" + getFechaHora() + "\t" + getEstadoCobro();
    }

    @Override
    public int compareTo(Venta o) {
        // Orden por fecha descendente + id
        int cmp = o.getFechaHora().compareTo(this.fechaHora);
        if (cmp == 0) {
            cmp = Integer.compare(this.id, o.getId());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<Venta> lista) {
        int max = 0;
        for (Venta v : lista) {
            if (v.getId() > max) max = v.getId();
        }
        return max + 1;
    }
}