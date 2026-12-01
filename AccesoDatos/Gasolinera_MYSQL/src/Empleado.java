import java.time.LocalDate;
import java.util.LinkedList;

public class Empleado implements Comparable<Empleado> {
    private int id;
    private String numeroInterno;
    private String documentoIdentidad;
    private String nombre;
    private String telefono;
    private String email;
    private LocalDate fechaIncorporacion;
    private int estacionId;
    private Integer supervisorId; // nullable

    public Empleado(int id, String numeroInterno, String documentoIdentidad, String nombre, String telefono, String email, LocalDate fechaIncorporacion, int estacionId, Integer supervisorId) {
        this.id = id;
        this.numeroInterno = numeroInterno;
        this.documentoIdentidad = documentoIdentidad;
        this.nombre = nombre;
        this.telefono = telefono;
        this.email = email;
        this.fechaIncorporacion = fechaIncorporacion;
        this.estacionId = estacionId;
        this.supervisorId = supervisorId;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNumeroInterno() {
        return numeroInterno;
    }

    public void setNumeroInterno(String numeroInterno) {
        this.numeroInterno = numeroInterno;
    }

    public String getDocumentoIdentidad() {
        return documentoIdentidad;
    }

    public void setDocumentoIdentidad(String documentoIdentidad) {
        this.documentoIdentidad = documentoIdentidad;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public LocalDate getFechaIncorporacion() {
        return fechaIncorporacion;
    }

    public void setFechaIncorporacion(LocalDate fechaIncorporacion) {
        this.fechaIncorporacion = fechaIncorporacion;
    }

    public int getEstacionId() {
        return estacionId;
    }

    public void setEstacionId(int estacionId) {
        this.estacionId = estacionId;
    }

    public Integer getSupervisorId() {
        return supervisorId;
    }

    public void setSupervisorId(Integer supervisorId) {
        this.supervisorId = supervisorId;
    }

    public boolean tieneSupervisor() {
        return supervisorId != null;
    }

    public boolean esSupervisorDe(Empleado otro) {
        return this.id == otro.getSupervisorId();
    }

    @Override
    public String toString() {
        String sup = supervisorId != null ? supervisorId.toString() : "NINGUNO";
        return getId() + "\t" + getNumeroInterno() + "\t" + getDocumentoIdentidad() + "\t" + getNombre() + "\t" + getTelefono() + "\t" + getEmail() + "\t" + getFechaIncorporacion() + "\t" + getEstacionId() + "\t" + sup;
    }

    @Override
    public int compareTo(Empleado o) {
        // Orden por nombre (case-insensitive) + id
        int cmp = this.nombre.compareToIgnoreCase(o.getNombre());
        if (cmp == 0) {
            cmp = Integer.compare(this.id, o.getId());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<Empleado> lista) {
        int max = 0;
        for (Empleado e : lista) {
            if (e.getId() > max) max = e.getId();
        }
        return max + 1;
    }
}