import java.time.LocalDate;
import java.util.LinkedList;

public abstract class Producto implements Comparable<Producto> {
    private int id;
    private String referenciaComercial;
    private String descripcion;
    private double precioVenta;
    private String modalidad; // "envasado" o "granel"
    private String estadoComercializacion; // "activo" o "retirado"

    public Producto(int id, String referenciaComercial, String descripcion, double precioVenta, String modalidad, String estadoComercializacion) {
        this.id = id;
        this.referenciaComercial = referenciaComercial;
        this.descripcion = descripcion;
        this.precioVenta = precioVenta;
        this.modalidad = modalidad;
        this.estadoComercializacion = estadoComercializacion;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getReferenciaComercial() {
        return referenciaComercial;
    }

    public void setReferenciaComercial(String referenciaComercial) {
        this.referenciaComercial = referenciaComercial;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public double getPrecioVenta() {
        return precioVenta;
    }

    public void setPrecioVenta(double precioVenta) {
        this.precioVenta = precioVenta;
    }

    public String getModalidad() {
        return modalidad;
    }

    public void setModalidad(String modalidad) {
        this.modalidad = modalidad;
    }

    public String getEstadoComercializacion() {
        return estadoComercializacion;
    }

    public void setEstadoComercializacion(String estadoComercializacion) {
        this.estadoComercializacion = estadoComercializacion;
    }

    public boolean esEnvasado() {
        return "envasado".equalsIgnoreCase(modalidad);
    }

    public boolean esGranel() {
        return "granel".equalsIgnoreCase(modalidad);
    }

    public boolean estaActivo() {
        return "activo".equalsIgnoreCase(estadoComercializacion);
    }

    // Método abstracto para validar cantidad según modalidad
    public abstract boolean validarCantidad(double cantidad);

    // Método abstracto para calcular importe
    public abstract double calcularImporte(double cantidad);

    @Override
    public String toString() {
        return getId() + "\t" + getReferenciaComercial() + "\t" + getDescripcion() + "\t" + getPrecioVenta() + "\t" + getModalidad() + "\t" + getEstadoComercializacion();
    }

    @Override
    public int compareTo(Producto o) {
        return this.referenciaComercial.compareToIgnoreCase(o.getReferenciaComercial());
    }

    public static int ultimoId(LinkedList<Producto> lista) {
        int max = 0;
        for (Producto p : lista) {
            if (p.getId() > max) max = p.getId();
        }
        return max + 1;
    }
}