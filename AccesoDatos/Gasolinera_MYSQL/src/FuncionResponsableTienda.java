import java.util.LinkedList;

public class FuncionResponsableTienda implements Comparable<FuncionResponsableTienda> {
    private int id;
    private int asignacionFuncionId;
    private double presupuestoCompras;

    public FuncionResponsableTienda(int id, int asignacionFuncionId, double presupuestoCompras) {
        this.id = id;
        this.asignacionFuncionId = asignacionFuncionId;
        this.presupuestoCompras = presupuestoCompras;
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

    public double getPresupuestoCompras() {
        return presupuestoCompras;
    }

    public void setPresupuestoCompras(double presupuestoCompras) {
        this.presupuestoCompras = presupuestoCompras;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getAsignacionFuncionId() + "\t" + getPresupuestoCompras();
    }

    @Override
    public int compareTo(FuncionResponsableTienda o) {
        return Integer.compare(this.asignacionFuncionId, o.getAsignacionFuncionId());
    }

    public static int ultimoId(LinkedList<FuncionResponsableTienda> lista) {
        int max = 0;
        for (FuncionResponsableTienda f : lista) {
            if (f.getId() > max) max = f.getId();
        }
        return max + 1;
    }
}