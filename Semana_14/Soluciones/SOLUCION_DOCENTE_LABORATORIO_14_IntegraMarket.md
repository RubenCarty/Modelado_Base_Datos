# ⚠️ CONFIDENCIAL — SOLO PARA EL DOCENTE
# Solución completa del Laboratorio 14 — IntegraMarket: Subconsultas y Funciones SQL

Basado en: `Guia_Laboratorio_14_Estudiantes_BDI.docx`, `Guia_Laboratorio_14_Docentes_BDI.docx`, las carpetas `01_GUIADA/` y `02_AUTONOMA/` (con sus propios scripts SQL y CSV), y `04_Api_Rest.sql`. **Todas las cifras de este documento fueron calculadas ejecutando las consultas contra los datos reales de ambas bases** (no están inventadas). Explicado paso a paso para que puedas dictarlo directamente a tus alumnos.

---

## 0. Qué archivos enviar a los estudiantes (y en qué momento)

Este laboratorio usa **dos bases de datos distintas, a propósito**: una para la parte guiada en clase y otra, con datos diferentes, para que el trabajo autónomo no se resuelva de memoria.

| Momento | Qué envías | Para qué |
|---|---|---|
| **Antes de la sesión / al inicio** | `Guia_Laboratorio_14_Estudiantes_BDI.docx` | La guía que ellos siguen (sin las respuestas) |
| **Parte EN CLASE (secciones 1-7 + Power BI)** | `01_GUIADA/01_crear_BD.sql` y `01_GUIADA/02_cargar_BD_sin_importar_CSV.sql` | Crean y llenan `IntegraMarket_S12` |
| **Trabajo autónomo (Réplicas y Retos, fuera de clase)** | `02_AUTONOMA/01_crear_BD.sql` y `02_AUTONOMA/02_cargar_BD_sin_importar_CSV.sql` | Crean y llenan `IntegraMarket_S12_Autonomo` — **datos distintos**, para que practiquen de verdad y no copien resultados |
| Opcional | Los 5 CSV de cada carpeta (`Cliente.csv`, `Producto.csv`, `Pedido.csv`, `DetallePedido.csv`, `Empleado.csv`) | Solo si quieres que practiquen importar con el asistente de SSMS — **no son necesarios**, porque el script `02_cargar...` ya inserta los datos directamente |
| Para tu demo final (tú la proyectas, no se las des aún) | `04_Api_Rest.sql` | Demostración conceptual de API REST / JSON |

**No necesitas enviarles nada más.** No hay que descomprimir ningún ZIP ni importar ningún CSV a mano — los scripts `02_cargar_BD_sin_importar_CSV.sql` ya traen todos los datos como sentencias `INSERT` listas para ejecutar. Esa es justamente la ventaja de este laboratorio frente a otros de tu curso: cero fricción de importación.

### Aviso: la "Preparación" del docx tiene un nombre de archivo equivocado

La guía (ambas versiones, alumno y docente) dice: *"Ejecutar 01_crear_esquema.sql y luego 02_cargar_datos.sql."* **Esos nombres no existen.** Los archivos reales se llaman `01_crear_BD.sql` y `02_cargar_BD_sin_importar_CSV.sql`. Dile esto a la clase de palabra antes de que busquen el archivo equivocado y pierdan tiempo.

---

## 1. Preparación del entorno — paso a paso para principiantes

1. Abre **SSMS** y conéctate a tu instancia.
2. Abre `01_GUIADA/01_crear_BD.sql` → ejecútalo (F5). Esto crea la base `IntegraMarket_S12` y sus 5 tablas vacías: `Cliente`, `Producto`, `Pedido`, `DetallePedido`, `Empleado`.
3. Abre `01_GUIADA/02_cargar_BD_sin_importar_CSV.sql` → ejecútalo. Este archivo no necesita que ajustes ninguna ruta de carpeta — ya trae cada fila como una instrucción `INSERT INTO ... VALUES (...)`, así que simplemente la "copia y pega" dentro de la base.
4. Verifica:

```sql
USE IntegraMarket_S12;
GO
SELECT COUNT(*) FROM Cliente;        -- debe dar 60
SELECT COUNT(*) FROM Pedido;         -- debe dar 110
SELECT COUNT(*) FROM Producto;       -- debe dar 50
SELECT COUNT(*) FROM Empleado;       -- debe dar 20
SELECT COUNT(*) FROM DetallePedido;  -- debe dar 210
```

**El esquema real de las 5 tablas (para que entiendas cada columna antes de explicarla):**

| Tabla | Columnas |
|---|---|
| Cliente | idCliente (PK), nombre, apellido, ciudad, correo, fechaRegistro |
| Producto | idProducto (PK), nombreProducto, categoria, precio, stock |
| Pedido | idPedido (PK), idCliente (FK), fechaPedido, estado |
| DetallePedido | idDetalle (PK), idPedido (FK), idProducto (FK), cantidad, precioUnitario |
| Empleado | idEmpleado (PK), nombre, apellido, fechaIngreso, sueldo, idDepartamento |

**Dato importante para ti como docente:** los datos de `IntegraMarket_S12` fueron diseñados a propósito con "basura" controlada para que las funciones de texto tengan sentido real — por ejemplo, el **cliente 13** se llama literalmente `"  Carlos  "` (con 2 espacios antes y después) en la tabla `Cliente`. No es un error de importación: es intencional, para que la Sección 5 (LTRIM/RTRIM) tenga un caso real que limpiar.

---

## 2. Las 7 secciones guiadas — explicadas para principiantes, con resultados reales

### Sección 1 · IN / EXISTS / NOT EXISTS

**Analogía simple:** imagina una lista de 60 alumnos (Cliente) y una lista de asistencias a un taller (Pedido). `IN` y `EXISTS` responden la misma pregunta ("¿este alumno asistió alguna vez?") de dos formas distintas; `NOT EXISTS` pregunta lo contrario ("¿quién nunca asistió?").

```sql
-- A: clientes CON pedido (usando IN)
SELECT C.idCliente, C.nombre FROM dbo.Cliente C
WHERE C.idCliente IN (SELECT P.idCliente FROM dbo.Pedido P);

-- B: lo mismo con EXISTS (debe dar el mismo conteo que A)
SELECT C.idCliente, C.nombre FROM dbo.Cliente C
WHERE EXISTS (SELECT 1 FROM dbo.Pedido P WHERE P.idCliente = C.idCliente);

-- C: clientes SIN ningún pedido
SELECT C.idCliente, C.nombre FROM dbo.Cliente C
WHERE NOT EXISTS (SELECT 1 FROM dbo.Pedido P WHERE P.idCliente = C.idCliente);
```

**Resultados reales verificados:** A y B devuelven exactamente **45 clientes** (de 60) — coinciden, como debe ser. C devuelve los **15 clientes restantes** sin ningún pedido (por ejemplo: idCliente 1 José, 4 Camila, 12 Lucía, 21 José, 50 María...).

**Por qué EXISTS no duplica clientes con varios pedidos (pregunta de la guía):** `EXISTS` solo pregunta "¿hay al menos una fila que cumpla?" y se detiene ahí — no importa si el cliente tiene 1 o 10 pedidos, cuenta una sola vez. Es diferente de un `JOIN` normal, que sí repetiría al cliente una vez por cada pedido.

**Variante de la guía (clientes de Lima con operaciones):**
```sql
SELECT C.idCliente, C.nombre, C.ciudad FROM dbo.Cliente C
WHERE C.ciudad = 'Lima' AND EXISTS (SELECT 1 FROM dbo.Pedido P WHERE P.idCliente = C.idCliente);
```
**Resultado real: 7 clientes** de Lima tienen al menos un pedido.

### Sección 2 · DAY / MONTH / YEAR

```sql
SELECT idPedido, fechaPedido,
    DAY(fechaPedido) AS Dia, MONTH(fechaPedido) AS Mes, YEAR(fechaPedido) AS Anio
FROM dbo.Pedido WHERE YEAR(fechaPedido) = 2026;
```

**Resultado real: 87 pedidos** (de 110 totales) son del año 2026. Ejemplo de fila real: pedido 2, fecha 2026-06-17 → Día=17, Mes=6, Año=2026.

**Diferencia entre extraer el mes y filtrar por intervalo (pregunta de la guía):** `MONTH(fechaPedido)=6` te da **todos** los pedidos de junio, sin importar el año (junio 2025 Y junio 2026 juntos). Filtrar con un intervalo (`fechaPedido BETWEEN '2026-06-01' AND '2026-06-30'`) te da solo un mes de un año específico. Son preguntas de negocio distintas.

### Sección 3 · GETDATE / DATEADD / DATEDIFF

```sql
SELECT idCliente, nombre, fechaRegistro,
    GETDATE() AS FechaActual,
    DATEADD(DAY, 30, fechaRegistro) AS FechaSeguimiento,
    DATEDIFF(DAY, fechaRegistro, GETDATE()) AS DiasRegistrado
FROM dbo.Cliente;
```

**Resultado real (calculado con la fecha de hoy, 12 de diciembre de 2026 — a tus alumnos les saldrá un número ligeramente distinto si lo ejecutan otro día):**

| idCliente | fechaRegistro | DiasRegistrado (hoy) |
|---|---|---|
| 1 | 2025-06-08 | 552 |
| 2 | 2026-11-15 | 27 |
| 3 | 2024-04-22 | 964 |

**DATEDIFF(DAY,...) cuenta días completos o límites de día (pregunta de la guía):** cuenta **límites de calendario cruzados**, no 24 horas exactas. Si un cliente se registró el 2026-12-11 a las 23:59 y hoy es 2026-12-12 a las 00:01, `DATEDIFF(DAY,...)` ya marca **1 día**, aunque hayan pasado solo 2 minutos reales. Es un detalle que confunde mucho a los alumnos — insiste en él.

### Sección 4 · CONCAT / LEN / SUBSTRING

```sql
SELECT idCliente, CONCAT(nombre,' ',apellido) AS NombreCompleto,
    LEN(nombre) AS LongitudNombre, SUBSTRING(nombre,1,3) AS Prefijo
FROM dbo.Cliente;
```

**Usa el cliente 13 como ejemplo estrella en clase** (nombre real: `"  Carlos  "`, con espacios):
- `NombreCompleto` = `"  Carlos   Pérez"` (los espacios de "nombre" quedan pegados, se ve raro).
- `LongitudNombre` = **10** (2 espacios + "Carlos" (6) + 2 espacios = 10, no 6 como uno esperaría).
- `Prefijo` = `"  C"` (los primeros 3 caracteres son 2 espacios y la C — no "Car" como uno esperaría).

**Qué devuelve SUBSTRING si el nombre tiene menos de 3 caracteres (pregunta de la guía):** devuelve lo que haya, sin rellenar ni dar error — si el nombre tiene solo 2 letras, `SUBSTRING(nombre,1,3)` te da esas 2 letras completas, no 3.

**Este resultado "raro" del cliente 13 es exactamente el gancho para pasar a la Sección 5.**

### Sección 5 · LOWER / UPPER / LTRIM / RTRIM

```sql
SELECT idCliente,
    UPPER(LTRIM(RTRIM(nombre))) AS NombreNormalizado,
    LOWER(LTRIM(RTRIM(correo))) AS CorreoNormalizado,
    LTRIM(RTRIM(ciudad)) AS CiudadLimpia
FROM dbo.Cliente;
```

**Resultado real, mismo cliente 13:** ahora `NombreNormalizado` = **"CARLOS"** (limpio, sin espacios). El **cliente 17** también tiene su `ciudad` guardada con espacios (`" Cusco "`); con `LTRIM(RTRIM(ciudad))` queda **"Cusco"** limpio. Muéstrales el antes (Sección 4) y el después (Sección 5) del mismo cliente — es la mejor forma de que entiendan por qué limpiar datos de texto es un paso real de trabajo, no un ejercicio artificial.

**Qué espacios elimina cada uno (pregunta de la guía):** `LTRIM` quita los espacios **solo del inicio** ("Left"); `RTRIM` quita los espacios **solo del final** ("Right"). Ninguno de los dos toca espacios que estén en medio del texto (por ejemplo, "Carlos" con doble espacio interno seguiría teniendo ese doble espacio).

### Sección 6 · CAST / CONVERT

```sql
SELECT idProducto, nombreProducto,
    CAST(precio AS DECIMAL(12,2)) AS PrecioDecimal,
    CONVERT(VARCHAR(20), precio) AS PrecioTexto
FROM dbo.Producto;

SELECT idPedido, CONVERT(VARCHAR(10), fechaPedido, 103) AS FechaDDMMYYYY
FROM dbo.Pedido;
```

**Diferencia entre convertir un tipo y formatear una fecha (pregunta de la guía):** `CAST`/`CONVERT` de un número solo cambia **el tipo de dato** (de decimal a texto), el valor se ve igual. `CONVERT` de una fecha con el código **103** además cambia **cómo se ve** la fecha (de `2026-06-17` a `17/06/2026`) — ese número 103 es un "código de estilo" propio de SQL Server, no algo que se adivine.

### Sección 7 · Integración (subconsultas + funciones juntas)

```sql
SELECT C.idCliente,
    UPPER(LTRIM(RTRIM(CONCAT(C.nombre,' ',C.apellido)))) AS Cliente,
    CONVERT(VARCHAR(10), C.fechaRegistro, 103) AS Registro,
    DATEDIFF(DAY, C.fechaRegistro, GETDATE()) AS DiasRegistrado
FROM dbo.Cliente C
WHERE EXISTS (
    SELECT 1 FROM dbo.Pedido P
    WHERE P.idCliente = C.idCliente AND P.fechaPedido >= DATEADD(DAY,-365,GETDATE())
);
```

**Resultado real (con la fecha de hoy): 42 clientes** tienen al menos un pedido en los últimos 365 días. Ejemplos reales: `VALERIA SALAZAR` (27 días registrada), `ANDRÉS PÉREZ` (964 días registrado, pero con pedido reciente igual).

**¿Qué ocurre si ningún pedido cumple el intervalo? (pregunta de la guía):** la consulta simplemente devolvería 0 filas — no es un error, solo significa que nadie compró en esa ventana de tiempo. **Para adaptarla a "clientes SIN pedidos recientes"**, cambia `EXISTS` por `NOT EXISTS` con la misma condición interna.

---

## 3. Demostración SQL + Power BI — paso a paso para quien nunca lo usó

**Objetivo:** 3 indicadores + 2 gráficos, conectados en vivo a `IntegraMarket_S12`.

1. Abre **Power BI Desktop** → **Obtener datos** → **SQL Server**. Servidor: el tuyo. Base de datos: `IntegraMarket_S12`. Modo **Import**.
2. En el Navegador, marca las tablas `Cliente`, `Pedido`, `Producto`, `DetallePedido` → **Cargar**.
3. En **Vista Modelo**, confirma que Power BI detectó las relaciones automáticamente (Cliente→Pedido por idCliente; Pedido→DetallePedido por idPedido; DetallePedido→Producto por idProducto). Si no las detectó, créalas arrastrando una columna sobre la otra.
4. Crea 3 medidas (clic derecho sobre `Pedido` → **Nueva medida**):

```dax
Total Clientes = DISTINCTCOUNT(Cliente[idCliente])
Total Pedidos = COUNTROWS(Pedido)
Ventas Totales = SUMX(DetallePedido, DetallePedido[cantidad] * DetallePedido[precioUnitario])
```

5. Agrega 3 **tarjetas** (una por medida) en la parte superior del lienzo.
6. **Gráfico 1 (por ciudad):** barras — eje = `Cliente[ciudad]`, valor = `Total Pedidos` (o cuenta de pedidos). Con los datos reales de `IntegraMarket_S12`, Lima debería mostrar más pedidos que ciudades más pequeñas (verifica tú mismo al conectar, ya que esto depende de qué clientes de cada ciudad hicieron pedidos).
7. **Gráfico 2 (por categoría):** barras — eje = `Producto[categoria]`, valor = suma de `cantidad * precioUnitario` (ventas).
8. Guarda como `IntegraMarket_S12.pbix`.

**Evidencia a pedir:** una captura con las 3 tarjetas y los 2 gráficos visibles, y que el total de pedidos del dashboard coincida con `SELECT COUNT(*) FROM Pedido` = 110 en SSMS.

---

## 4. Demostración docente: API REST y JSON (tú la proyectas, 10 minutos)

```sql
USE IntegraMarket_S12;
GO

-- 1. Mostrar 5 clientes "normales"
SELECT TOP 5 idCliente, nombre, apellido, ciudad
FROM dbo.Cliente
ORDER BY idCliente;

-- 2. La misma consulta, pero como JSON
SELECT TOP 5 idCliente, nombre, apellido, ciudad
FROM dbo.Cliente
ORDER BY idCliente
FOR JSON PATH;
```

**Qué explicar, en palabras simples:** una API REST es un "mesero" que recibe una petición por internet (por ejemplo, una app pidiendo "dame los clientes") y responde en un formato de texto llamado JSON — que es básicamente la misma información de la tabla, pero escrita como texto con llaves `{}` y corchetes `[]`, para que cualquier programa (una app web, un celular) la pueda leer sin necesitar saber SQL. `FOR JSON PATH` es el "traductor" que convierte el resultado de tu consulta a ese formato automáticamente. Aclara que este archivo JSON es **solo una simulación local** — no hay ningún servidor corriendo de verdad en esta demo (eso se vería con Flask y `app.py`, que es opcional y queda fuera del alcance de esta sesión).

---

## 5. TRABAJO AUTÓNOMO — resuelto con la base `IntegraMarket_S12_Autonomo`

> **Recuerda indicarles que usen la carpeta `02_AUTONOMA/`** (ejecutar su propio `01_crear_BD.sql` y `02_cargar_BD_sin_importar_CSV.sql`) — esta base tiene **datos distintos** a la de clase, así que los números de abajo NO coinciden con los de las secciones 1-7, y eso es intencional.

### Réplica 1 · Productos vendidos en pedidos del año 2026

```sql
USE IntegraMarket_S12_Autonomo;
GO
SELECT DISTINCT Pr.idProducto, UPPER(Pr.nombreProducto) AS NombreProducto
FROM dbo.Producto Pr
WHERE Pr.idProducto IN (
    SELECT DP.idProducto
    FROM dbo.DetallePedido DP
    INNER JOIN dbo.Pedido Pe ON Pe.idPedido = DP.idPedido
    WHERE YEAR(Pe.fechaPedido) = 2026
)
ORDER BY Pr.idProducto;
```

**Resultado real verificado: 42 productos distintos** fueron vendidos en pedidos de 2026 (de 50 productos en total). **Explica por qué el `IN` necesita una subconsulta con JOIN:** `Producto` no tiene una columna de fecha — la fecha vive en `Pedido`, y la conexión producto↔pedido vive en `DetallePedido`. Por eso la subconsulta tiene que atravesar 2 tablas para llegar al dato que necesita el `IN`.

### Réplica 2 · Clientes sin pedidos y antigüedad

```sql
SELECT C.idCliente,
    LTRIM(RTRIM(CONCAT(C.nombre,' ',C.apellido))) AS NombreCompleto,
    DATEDIFF(DAY, C.fechaRegistro, GETDATE()) AS DiasDesdeRegistro
FROM dbo.Cliente C
WHERE NOT EXISTS (SELECT 1 FROM dbo.Pedido P WHERE P.idCliente = C.idCliente)
ORDER BY C.idCliente;
```

**Resultado real: 15 clientes** nunca hicieron un pedido en esta base. Ejemplos reales (con la fecha de hoy): Valeria Quispe (552 días registrada), Diego Pérez (1,067 días), Ana Flores (128 días).

### Reto 1 · Auditoría de ventas por fecha (productos sin ventas en 90 días)

```sql
SELECT Pr.idProducto, Pr.categoria,
    UPPER(Pr.nombreProducto) AS NombreProducto,
    CONVERT(VARCHAR(20), Pr.precio) AS PrecioTexto
FROM dbo.Producto Pr
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.DetallePedido DP
    INNER JOIN dbo.Pedido Pe ON Pe.idPedido = DP.idPedido
    WHERE DP.idProducto = Pr.idProducto
      AND Pe.fechaPedido >= DATEADD(DAY,-90,GETDATE())
)
ORDER BY Pr.idProducto;
```

**Resultado real (con la fecha de hoy, 2026-12-12): 25 productos** (de 50) no tuvieron ninguna venta en los últimos 90 días. Ejemplos reales: Monitor Modelo 001 (S/103.75), Impresora Modelo 003 (S/161.25), Laptop Modelo 005 (S/218.75).

**Nota importante para ti (y para avisar a tus alumnos):** este resultado **cambia según el día en que lo ejecuten**, porque `GETDATE()` siempre es "ahora mismo". No es un error si a un alumno le sale un número distinto al tuyo — lo importante es que la lógica de la consulta sea correcta, no que el número coincida exactamente con el tuyo.

### Reto 2 · Reporte de integración completo

```sql
SELECT C.idCliente,
    UPPER(LTRIM(RTRIM(CONCAT(C.nombre,' ',C.apellido)))) AS NombreCompleto,
    LEN(LTRIM(RTRIM(CONCAT(C.nombre,' ',C.apellido)))) AS LongitudNombre,
    SUBSTRING(LTRIM(RTRIM(C.ciudad)),1,3) AS PrefijoCiudad,
    YEAR(C.fechaRegistro) AS AnioRegistro,
    MONTH(C.fechaRegistro) AS MesRegistro,
    DATEADD(DAY,30,C.fechaRegistro) AS FechaSeguimiento,
    CONVERT(VARCHAR(10), C.fechaRegistro, 103) AS FechaDDMMYYYY
FROM dbo.Cliente C
WHERE EXISTS (SELECT 1 FROM dbo.Pedido P WHERE P.idCliente = C.idCliente)
ORDER BY C.idCliente;
```

**Resultado real: 45 clientes** (de 60) tienen al menos un pedido y aparecen en este reporte. Primera fila real: cliente 2, `ANDRÉS MENDOZA`, longitud 14, prefijo `"Hua"` (de Huancayo), año 2026, mes 11, seguimiento 2026-12-15, fecha `15/11/2026`.

---

## 6. Evaluación / lista de cotejo (20 puntos) — ya viene en la guía, úsala tal cual

| Criterio | Puntos |
|---|---|
| IN / EXISTS / NOT EXISTS | 5 |
| Funciones de fecha | 4 |
| Funciones de cadena | 4 |
| CAST y CONVERT | 2 |
| Consulta integradora | 3 |
| Explicación y evidencias | 2 |
| **Total** | **20** |

---

## 7. Resumen de hallazgos que debes tener presentes

1. **La "Preparación" del docx (alumno y docente) nombra archivos que no existen** (`01_crear_esquema.sql`, `02_cargar_datos.sql`) — los reales son `01_crear_BD.sql` y `02_cargar_BD_sin_importar_CSV.sql`. Avísalo de palabra antes de la sesión.
2. **Este laboratorio usa 2 bases con datos distintos a propósito** (`IntegraMarket_S12` para la parte guiada, `IntegraMarket_S12_Autonomo` para réplicas/retos) — no mezcles los scripts de una carpeta con los de la otra.
3. **El cliente 13 (`"  Carlos  "`) y el cliente 17 (ciudad `" Cusco "`) tienen espacios intencionales** en `IntegraMarket_S12` — son el ejemplo perfecto para mostrar el "antes" (Sección 4) y "después" (Sección 5) de limpiar texto.
4. **Los resultados de las secciones con `GETDATE()` (3, 7, y los Retos 1-2) cambian según el día en que se ejecuten** — los números de este documento son válidos para el 12 de diciembre de 2026; no esperes que coincidan exactamente en otra fecha, solo que la lógica sea correcta.
5. Todas las cifras de este documento (45, 15, 87, 42, 25, etc.) fueron verificadas ejecutando las consultas reales contra ambas bases antes de entregarte este documento.
