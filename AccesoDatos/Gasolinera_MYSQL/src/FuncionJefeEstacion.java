import java.util.LinkedList;

public class FuncionJefeEstacion implements Comparable<FuncionJefeEstacion> {
    private int id;
    private int asignacionFuncionId;
    private String nivelAutorizacion; // "basico", "avanzado", "total"

    public FuncionJefeEstacion(int id, int asignacionFuncionId, String nivelAutorizacion) {
        this.id = id;
        this.asignacionFuncionId = asignacionFuncionId;
        this.nivelAutorizacion = nivelAutorizacion;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getAsignacionFuncionId() {
        return asignacionFuncionId;
    }

    public void setAsignacionFuncionId(int asignacionFuncionId) {
        this.asignacionFuncionId = asignacionFuncionId;
    }

    public String getNivelAutorizacion() {
        return nivelAutorizacion;
    }

    public void setNivelAutorizacion(String nivelAutorizacion) {
        this.nivelAutorizacion = nivelAutorizacion;
    }

    public int getNivelOrdinal() {
        switch (nivelAutorizacion.toLowerCase()) {
            case "basico": return 1;
            case "avanzado": return 2;
            case "total": return 3;
            default: return 0;
        }
    }

    public boolean puedeAutorizar(int nivelRequerido) {
        return this.getNivelOrdinal() >= nivelRequerido;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getAsignacionFuncionId() + "\t" + getNivelAutorizacion();
    }

    @Override
    public int compareTo(FuncionJefeEstacion o) {
        return Integer.compare(this.asignacionFuncionId, o.getAsignacionFuncionId());
    }

    public static int ultimoId(LinkedList<FuncionJefeEstacion> lista) {
        int max = 0;
        for (FuncionJefeEstacion f : lista) {
            if (f.getId() > max) max = f.getId();
        }
        return max + 1;
    }
}