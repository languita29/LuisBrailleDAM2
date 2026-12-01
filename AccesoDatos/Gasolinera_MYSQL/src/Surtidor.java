import java.util.LinkedList;

public class Surtidor implements Comparable<Surtidor> {
    private int id;
    private String codigoEquipo;
    private int numeroVisible;
    private int tipoCombustibleId;
    private String estadoServicio; // "disponible", "no disponible", "averiado"
    private int estacionId;

    public Surtidor(int id, String codigoEquipo, int numeroVisible, int tipoCombustibleId, String estadoServicio, int estacionId) {
        this.id = id;
        this.codigoEquipo = codigoEquipo;
        this.numeroVisible = numeroVisible;
        this.tipoCombustibleId = tipoCombustibleId;
        this.estadoServicio = estadoServicio;
        this.estacionId = estacionId;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getCodigoEquipo() {
        return codigoEquipo;
    }

    public void setCodigoEquipo(String codigoEquipo) {
        this.codigoEquipo = codigoEquipo;
    }

    public int getNumeroVisible() {
        return numeroVisible;
    }

    public void setNumeroVisible(int numeroVisible) {
        this.numeroVisible = numeroVisible;
    }

    public int getTipoCombustibleId() {
        return tipoCombustibleId;
    }

    public void setTipoCombustibleId(int tipoCombustibleId) {
        this.tipoCombustibleId = tipoCombustibleId;
    }

    public String getEstadoServicio() {
        return estadoServicio;
    }

    public void setEstadoServicio(String estadoServicio) {
        this.estadoServicio = estadoServicio;
    }

    public int getEstacionId() {
        return estacionId;
    }

    public void setEstacionId(int estacionId) {
        this.estacionId = estacionId;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getCodigoEquipo() + "\t" + getNumeroVisible() + "\t" + getTipoCombustibleId() + "\t" + getEstadoServicio() + "\t" + getEstacionId();
    }

    @Override
    public int compareTo(Surtidor o) {
        // Orden por estación y número visible
        if (this.estacionId != o.getEstacionId()) {
            return Integer.compare(this.estacionId, o.getEstacionId());
        }
        return Integer.compare(this.numeroVisible, o.getNumeroVisible());
    }

    public static int ultimoId(LinkedList<Surtidor> lista) {
        int max = 0;
        for (Surtidor s : lista) {
            if (s.getId() > max) max = s.getId();
        }
        return max + 1;
    }
}