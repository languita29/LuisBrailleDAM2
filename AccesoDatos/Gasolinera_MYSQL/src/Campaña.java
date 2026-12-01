import java.time.LocalDate;
import java.util.LinkedList;

public class Campaña implements Comparable<Campaña> {
    private int id;
    private String codigo;
    private String nombre;
    private String descripcion;
    private LocalDate fechaInicio;
    private LocalDate fechaFin;

    public Campaña(int id, String codigo, String nombre, String descripcion, LocalDate fechaInicio, LocalDate fechaFin) {
        this.id = id;
        this.codigo = codigo;
        this.nombre = nombre;
        this.descripcion = descripcion;
        this.fechaInicio = fechaInicio;
        this.fechaFin = fechaFin;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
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

    public boolean estaVigente(LocalDate fecha) {
        return !fecha.isBefore(fechaInicio) && !fecha.isAfter(fechaFin);
    }

    public boolean fechasValidas() {
        return !fechaFin.isBefore(fechaInicio);
    }

    @Override
    public String toString() {
        return getId() + "\t" + getCodigo() + "\t" + getNombre() + "\t" + (descripcion != null ? descripcion : "") + "\t" + getFechaInicio() + "\t" + getFechaFin();
    }

    @Override
    public int compareTo(Campaña o) {
        return this.codigo.compareToIgnoreCase(o.getCodigo());
    }

    public static int ultimoId(LinkedList<Campaña> lista) {
        int max = 0;
        for (Campaña c : lista) {
            if (c.getId() > max) max = c.getId();
        }
        return max + 1;
    }
}