import java.time.OffsetDateTime;

/**
 * Una hora de consumo del CSV.
 */
public class ConsumoHora {

    private OffsetDateTime fechaHora;
    private double consumoKwh;

    public ConsumoHora(OffsetDateTime fechaHora, double consumoKwh) {
        this.fechaHora = fechaHora;
        this.consumoKwh = consumoKwh;
    }

    public OffsetDateTime getFechaHora() {
        return fechaHora;
    }

    public void setFechaHora(OffsetDateTime fechaHora) {
        this.fechaHora = fechaHora;
    }

    public double getConsumoKwh() {
        return consumoKwh;
    }

    public void setConsumoKwh(double consumoKwh) {
        this.consumoKwh = consumoKwh;
    }

    @Override
    public String toString() {
        return "ConsumoHora\tfechaHora=" + fechaHora
                + "\tconsumoKwh=" + consumoKwh;
    }
}