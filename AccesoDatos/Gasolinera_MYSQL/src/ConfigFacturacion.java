import java.util.LinkedList;

public class ConfigFacturacion implements Comparable<ConfigFacturacion> {
    private int id;
    private String codigoConfiguracion;
    private String serieTickets;
    private int siguienteNumero;
    private String textoPie;
    private int estacionId;

    public ConfigFacturacion(int id, String codigoConfiguracion, String serieTickets, int siguienteNumero, String textoPie, int estacionId) {
        this.id = id;
        this.codigoConfiguracion = codigoConfiguracion;
        this.serieTickets = serieTickets;
        this.siguienteNumero = siguienteNumero;
        this.textoPie = textoPie;
        this.estacionId = estacionId;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getCodigoConfiguracion() {
        return codigoConfiguracion;
    }

    public void setCodigoConfiguracion(String codigoConfiguracion) {
        this.codigoConfiguracion = codigoConfiguracion;
    }

    public String getSerieTickets() {
        return serieTickets;
    }

    public void setSerieTickets(String serieTickets) {
        this.serieTickets = serieTickets;
    }

    public int getSiguienteNumero() {
        return siguienteNumero;
    }

    public void setSiguienteNumero(int siguienteNumero) {
        this.siguienteNumero = siguienteNumero;
    }

    public String getTextoPie() {
        return textoPie;
    }

    public void setTextoPie(String textoPie) {
        this.textoPie = textoPie;
    }

    public int getEstacionId() {
        return estacionId;
    }

    public void setEstacionId(int estacionId) {
        this.estacionId = estacionId;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getCodigoConfiguracion() + "\t" + getSerieTickets() + "\t" + getSiguienteNumero() + "\t" + (textoPie != null ? textoPie : "") + "\t" + getEstacionId();
    }

    @Override
    public int compareTo(ConfigFacturacion o) {
        return this.codigoConfiguracion.compareToIgnoreCase(o.getCodigoConfiguracion());
    }

    public static int ultimoId(LinkedList<ConfigFacturacion> lista) {
        int max = 0;
        for (ConfigFacturacion c : lista) {
            if (c.getId() > max) max = c.getId();
        }
        return max + 1;
    }
}