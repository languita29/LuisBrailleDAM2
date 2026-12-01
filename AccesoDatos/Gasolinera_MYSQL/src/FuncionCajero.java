import java.util.LinkedList;

public class FuncionCajero implements Comparable<FuncionCajero> {
    private int id;
    private int asignacionFuncionId;
    private double limiteDevoluciones;

    public FuncionCajero(int id, int asignacionFuncionId, double limiteDevoluciones) {
        this.id = id;
        this.asignacionFuncionId = asignacionFuncionId;
        this.limiteDevoluciones = limiteDevoluciones;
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

    public double getLimiteDevoluciones() {
        return limiteDevoluciones;
    }

    public void setLimiteDevoluciones(double limiteDevoluciones) {
        this.limiteDevoluciones = limiteDevoluciones;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getAsignacionFuncionId() + "\t" + getLimiteDevoluciones();
    }

    @Override
    public int compareTo(FuncionCajero o) {
        return Integer.compare(this.asignacionFuncionId, o.getAsignacionFuncionId());
    }

    public static int ultimoId(LinkedList<FuncionCajero> lista) {
        int max = 0;
        for (FuncionCajero f : lista) {
            if (f.getId() > max) max = f.getId();
        }
        return max + 1;
    }
}