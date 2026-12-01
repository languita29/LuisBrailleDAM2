import java.util.LinkedList;

public class TipoCombustible implements Comparable<TipoCombustible> {
    private int id;
    private String nombre;

    public TipoCombustible(int id, String nombre) {
        this.id = id;
        this.nombre = nombre;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getNombre();
    }

    @Override
    public int compareTo(TipoCombustible o) {
        return this.nombre.compareToIgnoreCase(o.getNombre());
    }

    public static int ultimoId(LinkedList<TipoCombustible> lista) {
        int max = 0;
        for (TipoCombustible t : lista) {
            if (t.getId() > max) max = t.getId();
        }
        return max + 1;
    }
}