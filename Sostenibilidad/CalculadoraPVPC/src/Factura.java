/**
 * Resultado del cálculo de la factura PVPC.
 */
public class Factura {

    private double kwhTotal;
    private double energia;
    private double potencia;
    private double impuestoElectrico;
    private double alquilerContador;
    private double baseImponible;
    private double iva;
    private double total;

    public Factura(double kwhTotal, double energia, double potencia, double impuestoElectrico,
            double alquilerContador, double baseImponible, double iva, double total) {
        this.kwhTotal = kwhTotal;
        this.energia = energia;
        this.potencia = potencia;
        this.impuestoElectrico = impuestoElectrico;
        this.alquilerContador = alquilerContador;
        this.baseImponible = baseImponible;
        this.iva = iva;
        this.total = total;
    }

    public double getKwhTotal() {
        return kwhTotal;
    }

    public void setKwhTotal(double kwhTotal) {
        this.kwhTotal = kwhTotal;
    }

    public double getEnergia() {
        return energia;
    }

    public void setEnergia(double energia) {
        this.energia = energia;
    }

    public double getPotencia() {
        return potencia;
    }

    public void setPotencia(double potencia) {
        this.potencia = potencia;
    }

    public double getImpuestoElectrico() {
        return impuestoElectrico;
    }

    public void setImpuestoElectrico(double impuestoElectrico) {
        this.impuestoElectrico = impuestoElectrico;
    }

    public double getAlquilerContador() {
        return alquilerContador;
    }

    public void setAlquilerContador(double alquilerContador) {
        this.alquilerContador = alquilerContador;
    }

    public double getBaseImponible() {
        return baseImponible;
    }

    public void setBaseImponible(double baseImponible) {
        this.baseImponible = baseImponible;
    }

    public double getIva() {
        return iva;
    }

    public void setIva(double iva) {
        this.iva = iva;
    }

    public double getTotal() {
        return total;
    }

    public void setTotal(double total) {
        this.total = total;
    }

    @Override
    public String toString() {
        return "Factura\tkwhTotal=" + kwhTotal
                + "\tenergia=" + energia
                + "\tpotencia=" + potencia
                + "\timpuestoElectrico=" + impuestoElectrico
                + "\talquilerContador=" + alquilerContador
                + "\tbaseImponible=" + baseImponible
                + "\tiva=" + iva
                + "\ttotal=" + total;
    }
}