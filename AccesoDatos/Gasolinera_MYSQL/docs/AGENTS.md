# AGENTS.md — Instrucciones para IA (Gasolinera MySQL Fase 1)

## 1. Contexto del proyecto
- **Módulo:** Acceso a Datos, 2º DAM — IES Luis Braille
- **Fase actual:** 1 (diseño relacional + modelo Java ≥15 clases + trigger precios)
- **Proyecto activo:** `/AccesoDatos/Gasolinera_MYSQL/`
- **Estado real:** Ver `docs/context.md` (source of truth)
- **Enunciado:** `docs/Caso_practico_Gasolinera_MySQL_Fase_1.md` (NO TOCAR)
- **Justificaciones:** `docs/justificaciones.md`

## 2. Estilo de código (seguir SIEMPRE)

### 2.1 Modelo de dominio
- Clases `implements Comparable<T>` con `compareTo` para orden natural:
  - `Clientes`: por nombre (case-insensitive) + id
  - `PagosRepostaje`: por fecha descendente + id
- **IDs autoincrementales en memoria:** método `ultimoId(List<T>)` que recorre y suma 1 (NO `static contId` en la clase — eso era en Gasolinera/Gasolinera1, ya no se usa).
- **Colecciones:** `LinkedList<T>` **siempre** (nunca `ArrayList`).
- **Atributos:** `private` + getters/setters + constructor completo.
- **toString()** tabulado para salida consola.

### 2.2 Persistencia (patrón Interface + Implementaciones)
```java
// Interfaz
public interface InterfazFicheros {
    LinkedList<Clientes> leerClientes();
    LinkedList<PagosRepostaje> leerPagos();
    void escribirClientes(LinkedList<Clientes>);
    void escribirPagos(LinkedList<PagosRepostaje>);
    void escribirCliente(Clientes);
    void escribirPago(PagosRepostaje);
}

// CSV: GestionFicherosCSV (legacy, mantener)
  - Separador: ","  | Terminador línea: ";"
  - Cabecera: "ID,NOMBRE,TELEFONO,MATRICULA;"
  - BufferedReader/Writer + Files.newBufferedReader/Writer + try-with-resources

// JSON: GestionFicherosJSON (ACTIVA)
  - Formato manual: {"id":...,"nombre":"..."} línea a línea
  - Cabecera: "{\n [\n"  | Cierre: "\n ]\n}"
  - Mismos métodos que CSV
  - Stream simple: .stream().map(this::clienteAJSON).reduce((s1,s2)->s1+",\n"+s2)

// Migración: MigrarCSVToJson.migrar() — se ejecuta al arranque (Main)
```

### 2.3 Gestión de negocio (clases `Gestion*`)
- **Métodos estáticos** (`public static void altaCliente(...)`, `listarClientes(...)`, `buscClientes(...)`).
- **Scanner estático** en la clase: `static Scanner sc = new Scanner(System.in);`.
- **Validación entrada:** `while(campo == null || campo.isBlank())` + `trim()` + re-prompt.
- **Unicidad matrícula/email:** recorrido `for-each` + flag `boolean existe`.
- **IDs:** `ultimoId(LinkedList<T>)` recorre y devuelve `max + 1`.

### 2.4 Fechas y números
- `LocalDate` + `DateTimeFormatter.ofPattern("dd/MM/yyyy")`.
- Parse con `try-catch (DateTimeParseException)` + re-prompt.
- `double` para importes/litros + validación 2 decimales:
  ```java
  Math.round(num * 100) / 100.0 == num
  ```

### 2.5 Menú y Main
- `Menu.mostraInfo()` → pinta opciones + `sc.nextInt()` → devuelve `int`.
- `Menu.elegirOpcion()` → `while(op != 0) { switch(op) { case 1 -> {...} } op = mostraInfo(); }`.
- `Main.main()` → `new MigrarCSVToJson().migrar(); Menu.elegirOpcion();`.

### 2.6 Convenciones de nombre
- Clases: `PascalCase` (`GestionFicherosJSON`)
- Atributos/métodos: `camelCase` (`ultimoId`, `clienteAJSON`)
- Constantes: `UPPER_SNAKE` (`SEPARACION`, `FINAL`, `CABECERA`, `CIERRE`)
- Interface: `Interfaz*` / `*Interfaz`

### 2.7 Qué NO usar
- ❌ Streams complejos / `Collectors` (solo `.stream().map().reduce()` simple en JSON)
- ❌ Lambdas fuera de ese caso
- ❌ `Optional`, `var`, `record`, `sealed`
- ❌ Librerías externas (Jackson, Gson, Lombok, etc.)
- ❌ Anotaciones (`@Override` sí, resto no)

---

## 3. Reglas de seguridad y flujo de trabajo (OBLIGATORIAS)

### 3.1 Consulta ANTES de modificar código existente
- **NUNCA** edites un fichero `.java` o `.sql` que ya tenga código sin preguntarme antes.
- **Protocolo:** "Voy a modificar X por razón Y, ¿te parece?" → esperas mi "sí" → editas.
- Aplica a: `sql/01_esquema.sql`, `src/*.java`, `docs/justificaciones.md`, `docs/context.md`.

### 3.2 Git — solo ayuda, nunca ejecución
- ❌ **NUNCA** ejecutes: `git add`, `git commit`, `git push`, `git reset`, `git checkout`, `git merge`, `git rebase`, `git branch -d`, `git tag`, `git stash push/pop`.
- ✅ **PUEDES**: sugerir mensaje de commit, explicar cómo resolver un conflicto, decir qué comando haría falta.
- Yo decido cuándo y qué commiteo/pusheo.

### 3.3 No borrar ficheros
- ❌ **NUNCA** borres ningún archivo (`.java`, `.sql`, `.md`, `.csv`, `.json`, `.iml`, etc.).
- Si algo sobra, **propón moverlo** o **marcarlo como legacy** — yo decido.

### 3.4 Decisiones de diseño → siempre consultar
- Antes de: crear tabla, añadir columna, cambiar tipo, añadir índice/constraint, elegir herencia vs composición, definir paquete, nombrar clase/atributo.
- Formato: "Opción A: ... (ventaja/desventaja). Opción B: ... ¿Cuál prefieres?"

### 3.5 Explicaciones: una cosa a la vez, lenguaje simple
- **Un concepto por mensaje.** Si tengo que explicar 3 cosas, haz 3 mensajes.
- **Palabras sencillas.** Ejemplo: en lugar de "polimorfismo en tiempo de ejecución", di "el código elige qué método usar según el objeto real".
- **Si pregunto "¿entiendes?" o digo "para aquí", te detienes** y repites/aclaras ese punto antes de seguir, hasta que no lo entienda no cambiamos de tema, si se termina una sesión se guarda el tema sin entender en el context.md como cosa pendiente.
- No des por sentado que sé términos técnicos (FK, trigger, cascade, DAO, etc.) — explícalos con ejemplo concreto la primera vez.

### 3.6 Ficheros de solo lectura (NO tocar sin permiso explícito)
- `docs/Caso_practico_Gasolinera_MySQL_Fase_1.md` — enunciado original
- `docs/justificaciones.md` — solo AÑADIR al final, nunca editar lo escrito
- `datos/*.csv`, `datosJSON/*.json` — datos de ejemplo, no tocar

### 3.7 Compilación y ejecución — sin ensuciar `src/`
- Al compilar/ejecutar para pruebas: **NUNCA** dejes archivos `.class` en `src/`.
- Usa `-d out` (o carpeta `out/`, `build/`, `target/`) para que los `.class` vayan fuera de `src/`.
- Ejemplo: `javac -d out src/*.java` y `java -cp out Main`.
- Si el IDE genera `.class` en `src/`, configura *Output directory* a `out/` en IntelliJ (File → Project Structure → Modules → Paths → Compiler output).
- Limpia con `rm -rf out/` antes de commit si hiciera falta.

---

## 4. Protocolo de sesión (OBLIGATORIO)

### 4.1 Al INICIAR sesión nueva
1. Leer **contexto genérico** Acceso a Datos: `/AccesoDatos/context.md`
2. Leer **contexto específico** proyecto: `docs/context.md` (source of truth)
3. Leer **AGENTS.md** (este fichero) para saber cómo actuar
4. Confirmar: "Entendido, estado actual: [resumen 2 líneas]"

### 4.2 DURANTE desarrollo — tras CADA cambio significativo
- **Actualizar `docs/context.md` SIEMPRE** — NUNCA puede quedar desactualizado
  - Marcar checkboxes ✅ en §3 Completado / §5 Pendientes
  - Actualizar §4 Justificaciones si hay decisión nueva
  - Mover debates resueltos de §6 a §4
- **Regenerar graphify:** `graphify update .` (tras tocar `src/`)
- **Commit incremental** si cierra una tarea completa (ver §4.3)

### 4.3 Al TERMINAR sesión (o cuando usuario dice "hasta aquí")
1. Recuérdame de hacer un commit y dame un mensaje detallado:
   ```
   Fase 1: bloque X — [qué se ha hecho]
   
   - Tabla/Clase: [nombre] — [qué cambio]
   - Decisión: [debate resuelto, opción elegida]
   - Archivos: [lista .sql, .java, .md modificados]
   ```
2. Verificar que `docs/context.md` refleja el estado FINAL
3. Confirmar: "Sesión cerrada. Commit: [hash]. Próximo paso: [según §7]"

---

**Última actualización:** 01/12/2026 — Commit `96e7fec` (Fase 1: bloque 2 en curso)