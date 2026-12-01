import java.time.LocalDate;
import java.util.LinkedList;

public class FuncionExpendedor implements Comparable<FuncionExpendedor> {
    private int id;
    private int asignacionFuncionId;
    private String numeroAcreditacion;
    private LocalDate caducidadAcreditacion;

    public FuncionExpendedor(int id, int asignacionFuncionId, String numeroAcreditacion, LocalDate caducidadAcreditacion) {
        this.id = id;
        this.asignacionFuncionId = asignacionFuncionId;
        this.numeroAcreditacion = numeroAcreditacion;
        this.caducidadAcreditacion = caducidadAcreditacion;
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

    public String getNumeroAcreditacion() {
        return numeroAcreditacion;
    }

    public void setNumeroAcreditacion(String numeroAcreditacion) {
        this.numeroAcreditacion = numeroAcreditacion;
    }

    public LocalDate getCaducidadAcreditacion() {
        return caducidadAcreditacion;
    }

    public void setCaducidadAcreditacion(LocalDate caducidadAcreditacion) {
        this.caducidadAcreditacion = caducidadAcreditacion;
    }

    public boolean acreditacionVigente() {
        return caducidadAcreditacion == null || !caducidadAcreditacion.isBefore(LocalDate.now());
    }

    @Override
    public String toString() {
        return getId() + "\t" + getAsignacionFuncionId() + "\t" + getNumeroAcreditacion() + "\t" + getCaducidadAcreditacion();
    }

    @Override
    public int compareTo(FuncionExpendedor o) {
        return Integer.compare(this.asignacionFuncionId, o.getAsignacionFuncionId());
    }

    public static int ultimoId(LinkedList<FuncionExpendedor> lista) {
        int max = 0;
        for (FuncionExpendedor f : lista) {
            if (f.getId() > max) max = f.getId();
        }
        return max + 1;
    }
}