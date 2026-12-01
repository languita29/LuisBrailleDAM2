import java.time.LocalDateTime;
import java.util.LinkedList;

public class PagoTienda implements Comparable<PagoTienda> {
    private int id;
    private int ventaId;
    private double importe;
    private LocalDateTime fechaHora;
    private String medioPago; // "efectivo", "tarjeta", "otro"

    public PagoTienda(int id, int ventaId, double importe, LocalDateTime fechaHora, String medioPago) {
        this.id = id;
        this.ventaId = ventaId;
        this.importe = importe;
        this.fechaHora = fechaHora;
        this.medioPago = medioPago;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getVentaId() {
        return ventaId;
    }

    public void setVentaId(int ventaId) {
        this.ventaId = ventaId;
    }

    public double getImporte() {
        return importe;
    }

    public void setImporte(double importe) {
        this.importe = importe;
    }

    public LocalDateTime getFechaHora() {
        return fechaHora;
    }

    public void setFechaHora(LocalDateTime fechaHora) {
        this.fechaHora = fechaHora;
    }

    public String getMedioPago() {
        return medioPago;
    }

    public void setMedioPago(String medioPago) {
        this.medioPago = medioPago;
    }

    @Override
    public String toString() {
        return getId() + "\t" + getVentaId() + "\t" + getImporte() + "\t" + getFechaHora() + "\t" + getMedioPago();
    }

    @Override
    public int compareTo(PagoTienda o) {
        int cmp = Integer.compare(this.ventaId, o.getVentaId());
        if (cmp == 0) {
            cmp = this.fechaHora.compareTo(o.getFechaHora());
        }
        return cmp;
    }

    public static int ultimoId(LinkedList<PagoTienda> lista) {
        int max = 0;
        for (PagoTienda p : lista) {
            if (p.getId() > max) max = p.getId();
        }
        return max + 1;
    }
}