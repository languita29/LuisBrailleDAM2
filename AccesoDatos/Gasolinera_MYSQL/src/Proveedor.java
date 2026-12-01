import java.util.LinkedList;

public class Proveedor implements Comparable<Proveedor> {
    private int id;
    private String codigoInterno;
    private String identificacionFiscal;
    private String razonSocial;
    private String telefono;
    private String email;

    public Proveedor(int id, String codigoInterno, String identificacionFiscal, String razonSocial, String telefono, String email) {
        this.id = id;
        this.codigoInterno = codigoInterno;
        this.identificacionFiscal = identificacionFiscal;
        this.razonSocial = razonSocial;
        this.telefono = telefono;
        this.email = email;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getCodigoInterno() {
        return codigoInterno;
    }

    public void setCodigoInterno(String codigoInterno) {
        this.codigoInterno = codigoInterno;
    }

    public String getIdentificacionFiscal() {
        return identificacionFiscal;
    }

    public void setIdentificacionFiscal(String identificacionFiscal) {
        this.identificacionFiscal = identificacionFiscal;
    }

    public String getRazonSocial() {
        return razonSocial;
    }

    public void setRazonSocial(String razonSocial) {
        this.razonSocial = razonSocial;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    @Override
    public String toString() {
        String tel = telefono != null ? telefono : "";
        String em = email != null ? email : "";
        return getId() + "\t" + getCodigoInterno() + "\t" + getIdentificacionFiscal() + "\t" + getRazonSocial() + "\t" + tel + "\t" + em;
    }

    @Override
    public int compareTo(Proveedor o) {
        return this.codigoInterno.compareToIgnoreCase(o.getCodigoInterno());
    }

    public static int ultimoId(LinkedList<Proveedor> lista) {
        int max = 0;
        for (Proveedor p : lista) {
            if (p.getId() > max) max = p.getId();
        }
        return max + 1;
    }
}