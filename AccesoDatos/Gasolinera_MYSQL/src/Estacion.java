import java.time.LocalDate;
import java.util.LinkedList;

public class Estacion implements Comparable<Estacion> {
    private int id;
    private String codigo;
    private String nombreComercial;
    private String direccion;
    private String telefono;
    private LocalDate fechaApertura;

    public Estacion(int id, String codigo, String nombreComercial, String direccion, String telefono, LocalDate fechaApertura) {
        this.id = id;
        this.codigo = codigo;
        this.nombreComercial = nombreComercial;
        this.direccion = direccion;
        this.telefono = telefono;
        this.fechaApertura = fechaApertura;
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

    public String getNombreComercial() {
        return nombreComercial;
    }

    public void setNombreComercial(String nombreComercial) {
        this.nombreComercial = nombreComercial;
    }

    public String getDireccion() {
        return direccion;
    }

    public void setDireccion(String direccion) {
        this.direccion = direccion;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public LocalDate getFechaApertura() {
        return fechaApertura;
    }

    public void setFechaApertura(LocalDate fechaApertura) {
        this.fechaApertura = fechaApertura;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getCodigo() + "\t" + getNombreComercial() + "\t" + getDireccion() + "\t" + getTelefono() + "\t" + getFechaApertura();
    }

    @Override
    public int compareTo(Estacion o) {
        return this.codigo.compareToIgnoreCase(o.getCodigo());
    }

    public static int ultimoId(LinkedList<Estacion> lista) {
        int max = 0;
        for (Estacion e : lista) {
            if (e.getId() > max) max = e.getId();
        }
        return max + 1;
    }
}