import java.util.LinkedList;

public class Cliente implements Comparable<Cliente> {
    private int id;
    private String codigo;
    private String nombre;
    private String telefono;
    private String email;

    public Cliente(int id, String codigo, String nombre, String telefono, String email) {
        this.id = id;
        this.codigo = codigo;
        this.nombre = nombre;
        this.telefono = telefono;
        this.email = email;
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

    public boolean tieneTarjeta() {
        // Se determina consultando la tabla tarjeta_fidelizacion
        return false; // placeholder
    }

    @Override
    public String toString() {
        String tel = telefono != null ? telefono : "";
        String em = email != null ? email : "";
        return getId() + "\t" + getCodigo() + "\t" + getNombre() + "\t" + tel + "\t" + em;
    }

    @Override
    public int compareTo(Cliente o) {
        // Orden por nombre (case-insensitive) + id
        int cmp = this.nombre.compareToIgnoreCase(o.getNombre());
        if (cmp == 0) {
            cmp = Integer.compare(this.id, o.getId());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<Cliente> lista) {
        int max = 0;
        for (Cliente c : lista) {
            if (c.getId() > max) max = c.getId();
        }
        return max + 1;
    }
}