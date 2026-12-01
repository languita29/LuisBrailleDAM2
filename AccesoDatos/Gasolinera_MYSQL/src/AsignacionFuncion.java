import java.time.LocalDate;
import java.util.LinkedList;

public class AsignacionFuncion implements Comparable<AsignacionFuncion> {
    private int id;
    private int empleadoId;
    private int tipoFuncionId;
    private LocalDate fechaInicio;
    private LocalDate fechaFin; // null = activo

    public AsignacionFuncion(int id, int empleadoId, int tipoFuncionId, LocalDate fechaInicio, LocalDate fechaFin) {
        this.id = id;
        this.empleadoId = empleadoId;
        this.tipoFuncionId = tipoFuncionId;
        this.fechaInicio = fechaInicio;
        this.fechaFin = fechaFin;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getEmpleadoId() {
        return empleadoId;
    }

    public void setEmpleadoId(int empleadoId) {
        this.empleadoId = empleadoId;
    }

    public int getTipoFuncionId() {
        return tipoFuncionId;
    }

    public void setTipoFuncionId(int tipoFuncionId) {
        this.tipoFuncionId = tipoFuncionId;
    }

    public LocalDate getFechaInicio() {
        return fechaInicio;
    }

    public void setFechaInicio(LocalDate fechaInicio) {
        this.fechaInicio = fechaInicio;
    }

    public LocalDate getFechaFin() {
        return fechaFin;
    }

    public void setFechaFin(LocalDate fechaFin) {
        this.fechaFin = fechaFin;
    }

    public boolean estaActiva() {
        return fechaFin == null;
    }

    public boolean solapaCon(AsignacionFuncion otra) {
        if (this.empleadoId != otra.getEmpleadoId()) return false;
        if (this.tipoFuncionId != otra.getTipoFuncionId()) return false;
        if (this.id == otra.getId()) return false;

        LocalDate ini1 = this.fechaInicio;
        LocalDate fin1 = this.fechaFin != null ? this.fechaFin : LocalDate.MAX;
        LocalDate ini2 = otra.getFechaInicio();
        LocalDate fin2 = otra.getFechaFin() != null ? otra.getFechaFin() : LocalDate.MAX;

        return !(fin1.isBefore(ini2) || fin2.isBefore(ini1));
    }

    @Override
    public String toString() {
        String fin = fechaFin != null ? fechaFin.toString() : "ACTIVA";
        return getId() + "\t" + getEmpleadoId() + "\t" + getTipoFuncionId() + "\t" + getFechaInicio() + "\t" + fin;
    }

    @Override
    public int compareTo(AsignacionFuncion o) {
        // Orden por empleado, luego fecha inicio descendente
        int cmp = Integer.compare(this.empleadoId, o.getEmpleadoId());
        if (cmp == 0) {
            cmp = o.getFechaInicio().compareTo(this.fechaInicio); // descendente
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<AsignacionFuncion> lista) {
        int max = 0;
        for (AsignacionFuncion a : lista) {
            if (a.getId() > max) max = a.getId();
        }
        return max + 1;
    }
}